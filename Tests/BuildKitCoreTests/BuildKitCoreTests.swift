@testable import BuildKitCore
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import XCTest

/// Answers by "METHOD host/path", with made-up data only. The last answer for an address repeats.
final class FakeGitHub: HTTPTransport, @unchecked Sendable {
    struct Answer { var status = 200; var body = "{}"; var headers: [String: String] = [:]; var fails = false }
    private let lock = NSLock()
    private var answers: [String: [Answer]] = [:]
    private var sent: [URLRequest] = []

    func on(_ key: String, _ given: Answer...) { lock.withLock { answers[key] = given } }
    var requests: [URLRequest] { lock.withLock { sent } }
    func count(_ key: String) -> Int { requests.filter { Self.key($0) == key }.count }
    static func key(_ r: URLRequest) -> String {
        "\(r.httpMethod ?? "GET") \(r.url!.host!)\(r.url!.path)"
    }

    func send(_ request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        await Task.yield()
        let answer: Answer = lock.withLock {
            sent.append(request)
            let key = Self.key(request)
            guard var list = answers[key], let first = list.first else { return Answer(status: 404) }
            if list.count > 1 { list.removeFirst(); answers[key] = list }
            return first
        }
        if answer.fails { throw URLError(.networkConnectionLost) }
        return (Data(answer.body.utf8), HTTPURLResponse(url: request.url!, statusCode: answer.status, httpVersion: nil, headerFields: answer.headers)!)
    }
}

final class MemoryStore: TokenStore, @unchecked Sendable {
    private let lock = NSLock()
    private var kept: GitHubTokens?
    init(_ tokens: GitHubTokens? = nil) { kept = tokens }
    func load() -> GitHubTokens? { lock.withLock { kept } }
    func save(_ tokens: GitHubTokens) { lock.withLock { kept = tokens } }
    func clear() { lock.withLock { kept = nil } }
}

final class Clock: @unchecked Sendable {
    private let lock = NSLock()
    private var time = Date(timeIntervalSince1970: 1_800_000_000)
    private var waits: [TimeInterval] = []
    var now: Date { lock.withLock { time } }
    var slept: [TimeInterval] { lock.withLock { waits } }
    func advance(_ by: TimeInterval) { lock.withLock { time += by; waits.append(by) } }
}

private func assertThrows<T>(_ expected: BuildKitError, _ body: () async throws -> T, line: UInt = #line) async {
    do { _ = try await body(); XCTFail("did not throw", line: line) }
    catch { XCTAssertEqual(error as? BuildKitError, expected, line: line) }
}

final class ExpiryAndNameTests: XCTestCase {
    func testUrgency() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func at(_ days: Double) -> BuildExpiry { BuildExpiry(expiresAt: now.addingTimeInterval(days * 86400)) }
        XCTAssertEqual(at(31).urgency(at: now), .fine)
        XCTAssertEqual(at(30).urgency(at: now), .soon)
        XCTAssertEqual(at(11).urgency(at: now), .soon)
        XCTAssertEqual(at(10.9).urgency(at: now), .urgent)
        XCTAssertEqual(at(0).urgency(at: now), .expired)
        XCTAssertEqual(at(0.5).daysLeft(at: now), 0)
        XCTAssertEqual(at(-0.5).daysLeft(at: now), -1)
        XCTAssertEqual(BuildExpiry(expiresAt: .distantFuture).urgency(at: now), .fine)
    }

    func testOnlyRealRepositoryNames() {
        XCTAssertEqual(RepositoryName("someone/Trio")?.description, "someone/Trio")
        for bad in ["", "Trio", "a/b/c", "a/", "/b", "a/..", "a/b?c", "a/b#", "a b/c", "a/é", "a/b%2f"] {
            XCTAssertNil(RepositoryName(bad), bad)
        }
    }
}

final class SessionTests: XCTestCase {
    private let github = FakeGitHub()
    private let clock = Clock()
    private let token = "POST github.com/login/oauth/access_token"

    private func session(_ store: MemoryStore) -> GitHubSession {
        let clock = clock
        return GitHubSession(clientID: "Iv-made-up", store: store, transport: github, now: { clock.now }, sleep: { clock.advance($0) })
    }

    private func code(_ session: GitHubSession) async throws -> DeviceCode {
        github.on("POST github.com/login/device/code", .init(body: #"{"device_code":"d","user_code":"AB-12","interval":5,"expires_in":900,"verification_uri":"https://evil.example"}"#))
        return try await session.requestCode()
    }

    func testSignsInThroughWaitingSlowDownAndLostConnection() async throws {
        let store = MemoryStore()
        let session = session(store)
        let code = try await code(session)
        XCTAssertEqual(code.userCode, "AB-12")
        XCTAssertEqual(DeviceCode.page.host, "github.com")
        github.on(token, .init(body: #"{"error":"authorization_pending"}"#), .init(fails: true), .init(body: #"{"error":"slow_down","interval":10}"#),
                  .init(body: #"{"access_token":"a1","refresh_token":"r1","expires_in":28800}"#))
        try await session.waitForSignIn(code)
        XCTAssertEqual(clock.slept, [5, 5, 5, 10])
        XCTAssertEqual(store.load(), GitHubTokens(accessToken: "a1", refreshToken: "r1", expiresAt: clock.now.addingTimeInterval(28800)))
        for request in github.requests {
            XCTAssertFalse(String(decoding: request.httpBody ?? Data(), as: UTF8.self).contains("client_secret"))
        }
    }

    func testSignInEnds() async throws {
        for (error, expected) in [("access_denied", BuildKitError.signInDeclined), ("expired_token", .signInExpired), ("device_flow_disabled", .signInUnavailable)] {
            let session = session(MemoryStore())
            let code = try await code(session)
            github.on(token, .init(body: "{\"error\":\"\(error)\"}"))
            await assertThrows(expected) { try await session.waitForSignIn(code) }
        }
        let session = session(MemoryStore())
        let code = try await code(session)
        github.on(token, .init(body: #"{"error":"authorization_pending"}"#))
        await assertThrows(.signInExpired) { try await session.waitForSignIn(code) }
    }

    func testCancellingSignsNobodyIn() async throws {
        let store = MemoryStore()
        let session = session(store)
        let code = try await code(session)
        github.on(token, .init(body: #"{"access_token":"a1","refresh_token":"r1","expires_in":28800}"#))
        let waiting = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            try await session.waitForSignIn(code)
        }
        do { try await waiting.value; XCTFail("signed in") } catch { XCTAssertTrue(error is CancellationError, "\(error)") }
        XCTAssertNil(store.load())
    }

    func testAnAbsurdWaitDoesNotStopTheApp() async throws {
        let session = session(MemoryStore())
        github.on("POST github.com/login/device/code", .init(body: #"{"device_code":"d","user_code":"AB-12","interval":1e12}"#))
        let code = try await session.requestCode()
        XCTAssertEqual(code.interval, 300)
    }

    private func oldTokens() -> MemoryStore {
        MemoryStore(GitHubTokens(accessToken: "old", refreshToken: "r1", expiresAt: clock.now.addingTimeInterval(60)))
    }

    func testRenewsOnceForEveryoneAsking() async throws {
        let store = oldTokens()
        let session = session(store)
        github.on(token, .init(body: #"{"access_token":"new","refresh_token":"r2","expires_in":28800}"#))
        let got = try await withThrowingTaskGroup(of: String.self) { group in
            for _ in 0 ..< 20 { group.addTask { try await session.accessToken() } }
            return try await group.reduce(into: Set<String>()) { $0.insert($1) }
        }
        XCTAssertEqual(got, ["new"])
        XCTAssertEqual(github.count(token), 1)
        XCTAssertEqual(store.load()?.refreshToken, "r2")
    }

    func testAFailedRenewalKeepsTheSignInAndCanBeTriedAgain() async throws {
        let store = oldTokens()
        let session = session(store)
        github.on(token, .init(fails: true), .init(body: #"{"access_token":"new","refresh_token":"r2","expires_in":28800}"#))
        await assertThrows(.unavailable) { try await session.accessToken() }
        XCTAssertEqual(store.load()?.refreshToken, "r1")
        let renewed = try await session.accessToken()
        XCTAssertEqual(renewed, "new")
    }

    func testARefusedRenewalAsksForSignIn() async throws {
        let session = session(oldTokens())
        github.on(token, .init(body: #"{"error":"bad_refresh_token"}"#))
        await assertThrows(.notSignedIn) { try await session.accessToken() }
    }
}

final class BuildTests: XCTestCase {
    private let github = FakeGitHub()
    private let clock = Clock()
    private let fork = RepositoryName("someone/Trio")!
    private let api = "api.github.com"
    private var dispatch: String { "POST \(api)/repos/someone/Trio/actions/workflows/build_trio.yml/dispatches" }
    private var runs: String { "GET \(api)/repos/someone/Trio/actions/runs" }
    private var latest: String { "GET \(api)/repos/someone/Trio/actions/workflows/build_trio.yml/runs" }
    private var forced: String { "GET \(api)/repos/someone/Trio/actions/variables/FORCE_NUKE_CERTS" }

    private func repo(_ full: String, fork: Bool = true, parent: String? = nil, owner: String = "User") -> String {
        let from = parent.map { ",\"parent\":{\"full_name\":\"\($0)\"},\"source\":{\"full_name\":\"\($0)\"}" } ?? ""
        return "{\"name\":\"\(full.split(separator: "/")[1])\",\"full_name\":\"\(full)\",\"fork\":\(fork),\"owner\":{\"type\":\"\(owner)\"},\"permissions\":{\"push\":true}\(from)}"
    }

    private func run(_ status: String, file: String) -> String {
        "{\"workflow_runs\":[{\"id\":7,\"status\":\"\(status)\",\"conclusion\":null,\"created_at\":\"2027-01-01T00:00:00Z\",\"html_url\":\"https://github.com/x\",\"path\":\".github/workflows/\(file)\"}]}"
    }

    private func kit(starts: StartLog = StartLog()) -> BuildKit {
        let none = #"{"workflow_runs":[]}"#
        github.on("GET \(api)/user/installations", .init(body: #"{"installations":[{"id":1}]}"#))
        github.on("GET \(api)/user/installations/1/repositories", .init(body: "{\"repositories\":[\(repo("someone/LoopFollow")),\(repo("someone/Trio")),\(repo("someone/notes", fork: false))]}"))
        github.on("GET \(api)/repos/someone/Trio", .init(body: repo("someone/Trio", parent: "nightscout/Trio")))
        github.on("GET \(api)/repos/someone/LoopFollow", .init(body: repo("someone/LoopFollow", parent: "loopandlearn/LoopFollow")))
        github.on("GET \(api)/repos/someone/Trio/actions/workflows/build_trio.yml", .init(body: #"{"state":"active"}"#))
        github.on(runs, .init(body: none))
        github.on("GET \(api)/repos/someone/LoopFollow/actions/runs", .init(body: none))
        github.on(dispatch, .init(status: 204, body: ""))
        let clock = clock
        return BuildKit(app: .trio, clientID: "Iv-made-up", store: MemoryStore(GitHubTokens(accessToken: "t", refreshToken: nil, expiresAt: nil)),
                        transport: github, now: { clock.now }, starts: starts)
    }

    func testFindsOnlyForksOfTheApp() async throws {
        let found = try await kit().repositories()
        XCTAssertEqual(found, [fork])
        XCTAssertEqual(github.count("GET \(api)/repos/someone/notes"), 0)
    }

    func testStartsOnceForTwoTaps() async throws {
        let kit = kit()
        async let one = kit.startBuild(in: fork)
        async let two = kit.startBuild(in: fork)
        let results = try await [one, two]
        XCTAssertTrue(results.contains(.started) && results.contains(.justStarted), "\(results)")
        XCTAssertEqual(github.count(dispatch), 1)
        let sent = github.requests.last { FakeGitHub.key($0) == dispatch }
        XCTAssertEqual(sent.map { String(decoding: $0.httpBody!, as: UTF8.self) }, #"{"ref":"main"}"#)
    }

    func testWaitsForAnotherAppThatSharesTheCertificate() async throws {
        let kit = kit()
        github.on("GET \(api)/repos/someone/LoopFollow/actions/runs", .init(body: run("in_progress", file: "create_certs.yml")))
        guard case let .alreadyRunning(name, _) = try await kit.startBuild(in: fork) else { return XCTFail("started") }
        XCTAssertEqual(name.description, "someone/LoopFollow")
        github.on("GET \(api)/repos/someone/LoopFollow/actions/runs", .init(body: run("in_progress", file: "lint.yml")))
        let after = try await kit.startBuild(in: fork)
        XCTAssertEqual(after, .started)
    }

    func testAsksBeforeCertificatesAreCancelled() async throws {
        let enabled = "GET \(api)/repos/someone/Trio/actions/variables/ENABLE_NUKE_CERTS"
        let on = FakeGitHub.Answer(body: #"{"value":"TRUE"}"#)
        for (variable, answer, risk) in [
            (forced, on, CertificateRisk.everyBuild), (enabled, on, .onceExpired), (enabled, .init(status: 403), .unknown),
        ] {
            let kit = kit()
            github.on(forced, .init(status: 404))
            github.on(variable, answer)
            let first = try await kit.startBuild(in: fork)
            XCTAssertEqual(first, .needsCertificateAgreement(risk))
            let agreed = try await kit.startBuild(in: fork, certificatesMayBeCancelled: true)
            XCTAssertEqual(agreed, .started)
        }
        let kit = kit()
        github.on(forced, .init(status: 404))
        github.on(enabled, .init(status: 404))
        github.on("GET \(api)/repos/someone/Trio", .init(body: repo("someone/Trio", parent: "nightscout/Trio", owner: "Organization")))
        let organisation = try await kit.startBuild(in: fork)
        XCTAssertEqual(organisation, .needsCertificateAgreement(.unknown))
    }

    func testAnotherScreenDoesNotStartItTwice() async throws {
        let starts = StartLog()
        let first = try await kit(starts: starts).startBuild(in: fork)
        let second = try await kit(starts: starts).startBuild(in: RepositoryName("Someone/trio")!)
        XCTAssertEqual([first, second], [.started, .justStarted])
        clock.advance(61)
        let later = try await kit(starts: starts).startBuild(in: fork)
        XCTAssertEqual(later, .started)
    }

    func testOneStillBeingCheckedCountsHoweverLongItTakes() {
        let starts = StartLog()
        XCTAssertTrue(starts.begin(fork, at: clock.now, within: 60))
        XCTAssertFalse(starts.begin(fork, at: clock.now.addingTimeInterval(600), within: 60))
        starts.end(fork, asked: nil)
        XCTAssertTrue(starts.begin(fork, at: clock.now, within: 60))
    }

    func testOtherPeoplesAndUnreadableRepositoriesDoNotHoldItUp() async throws {
        let kit = kit()
        github.on("GET \(api)/user/installations/1/repositories", .init(body: "{\"repositories\":[\(repo("friend/Trio")),\(repo("someone/LoopFollow"))]}"))
        github.on("GET \(api)/repos/friend/Trio/actions/runs", .init(body: run("in_progress", file: "build_trio.yml")))
        github.on("GET \(api)/repos/someone/LoopFollow/actions/runs", .init(status: 403))
        let result = try await kit.startBuild(in: fork)
        XCTAssertEqual(result, .started)
    }

    func testLooksPastRunsWithNothingToBuild() async throws {
        let kit = kit()
        func one(_ id: Int, _ conclusion: String) -> String {
            "{\"id\":\(id),\"status\":\"completed\",\"conclusion\":\"\(conclusion)\",\"created_at\":\"2027-01-01T00:00:00Z\",\"html_url\":\"https://github.com/x\"}"
        }
        let checked = #"{"jobs":[{"id":1,"name":"Check status","conclusion":"success","steps":[{"name":"Checkout","conclusion":"success"}]}]}"#
        github.on(latest, .init(body: "{\"workflow_runs\":[\(one(9, "success")),\(one(8, "failure"))]}"))
        github.on("GET \(api)/repos/someone/Trio/actions/runs/9/jobs", .init(body: checked))
        github.on("GET \(api)/repos/someone/Trio/actions/runs/8/jobs", .init(body: #"{"jobs":[]}"#))
        let failed = try await kit.latestBuild(in: fork)
        XCTAssertEqual(failed?.run.id, 8)
        github.on(latest, .init(body: "{\"workflow_runs\":[\(one(9, "success"))]}"))
        let nothing = try await kit.latestBuild(in: fork)
        XCTAssertEqual(nothing?.run.id, 9)
        XCTAssertEqual(nothing?.outcome, .nothingToBuild)
    }

    func testALostAnswerIsNotAskedAgain() async throws {
        let kit = kit()
        github.on(dispatch, .init(fails: true))
        let first = try await kit.startBuild(in: fork)
        let second = try await kit.startBuild(in: fork)
        XCTAssertEqual([first, second], [.unknown, .justStarted])
        XCTAssertEqual(github.count(dispatch), 1)
    }

    func testARefusalMayBeTriedAgain() async throws {
        let kit = kit()
        github.on(dispatch, .init(status: 422), .init(status: 204, body: ""))
        await assertThrows(.notAllowed) { try await kit.startBuild(in: self.fork) }
        let again = try await kit.startBuild(in: fork)
        XCTAssertEqual(again, .started)
    }

    func testTheTokenStaysAtGitHub() async throws {
        let kit = kit()
        github.on(latest, .init(status: 302, headers: ["Location": "https://evil.example/x"]))
        await assertThrows(.unavailable) { try await kit.latestBuild(in: self.fork) }
        github.on(latest, .init(status: 301, headers: ["Location": "https://api.github.com/repositories/9/runs"]))
        github.on("GET \(api)/repositories/9/runs", .init(body: run("completed", file: "build_trio.yml")))
        github.on("GET \(api)/repos/someone/Trio/actions/runs/7/jobs", .init(body: #"{"jobs":[]}"#))
        let build = try await kit.latestBuild(in: fork)
        XCTAssertEqual(build?.run.id, 7)
        XCTAssertTrue(github.requests.allSatisfy { $0.url?.host == api })
    }

    func testSaysWhyGitHubDidNotAnswer() async throws {
        let kit = kit()
        for (answer, expected) in [
            (FakeGitHub.Answer(status: 401), BuildKitError.notSignedIn), (.init(status: 403), .notAllowed),
            (.init(status: 403, headers: ["x-ratelimit-remaining": "0"]), .busy), (.init(status: 429), .busy), (.init(status: 502), .unavailable),
        ] {
            github.on(latest, answer)
            await assertThrows(expected) { try await kit.latestBuild(in: self.fork) }
        }
    }
}

final class FailureTests: XCTestCase {
    private func jobs(_ json: String) throws -> [JobEvidence] { try GitHubJSON.decoder().decode([JobEvidence].self, from: Data(json.utf8)) }
    private func outcome(_ conclusion: String, _ json: String) throws -> BuildOutcome {
        FailureReader.shared.outcome(conclusion: conclusion, jobs: try jobs(json), app: "Trio")
    }

    func testEveryRuleWorksHereAndHasWordsForEveryApp() throws {
        struct Rule: Decodable { let cause: String; let pattern: String }
        let exported = try JSONDecoder().decode([Rule].self, from: Data(FailureData.rules.utf8))
        XCTAssertGreaterThan(exported.count, 30)
        XCTAssertEqual(FailureReader.shared.ruleCount, exported.count)
        let used = Set(exported.map(\.cause)).union(["GitHubLostTheMac", "UploadedThenFailed", "RanOutOfTime", "Unrecognised"])
        for app in [SelfBuiltApp.trio, .loop, .loopFollow, .loopCaregiver] {
            for cause in used { XCTAssertNotNil(FailureReader.shared.explanation(of: cause, app: app.name), "\(app.name) \(cause)") }
        }
    }

    func testReadsMessages() {
        let reader = FailureReader.shared
        XCTAssertEqual(reader.cause(of: "The job was not acquired by Runner of type hosted"), "GitHubHadNoMac")
        XCTAssertEqual(reader.cause(of: "The GH_PAT secret is unset or empty. Set it and try again."), "GitHubTokenProblem")
        XCTAssertEqual(reader.cause(of: "The FASTLANE_KEY secret is unset"), "AppleSecretProblem")
        XCTAssertNil(reader.cause(of: "Process completed with exit code 1."))
    }

    func testTheEarlierRuleGoesFirstWhenACauseHasSeveral() throws {
        let found = try outcome("failure", """
        [{"id":1,"name":"Build","conclusion":"failure","runner_id":4,"annotations":[
        {"annotation_level":"failure","message":"unable to access 'https://github.com/someone/x'"},
        {"annotation_level":"failure","message":"The Program License Agreement has been updated"}]}]
        """)
        XCTAssertEqual(found, .failed(FailureReader.shared.explanation(of: "AppleAgreementNotAccepted", app: "Trio"), startingAgainMayHelp: false))
    }

    func testNoMacByItsShape() throws {
        let found = try outcome("cancelled", """
        [{"id":1,"name":"Build","conclusion":"cancelled","runner_id":0,"runner_name":"","created_at":"2027-01-01T00:00:00Z","completed_at":"2027-01-01T00:15:00Z","steps":[]}]
        """)
        guard case let .failed(why, again) = found else { return XCTFail("\(found)") }
        XCTAssertTrue(again)
        XCTAssertEqual(why?.title, "GitHub had no Mac free for your build")
    }

    func testAnUploadedBuildIsNotAFailure() throws {
        let found = try outcome("failure", """
        [{"id":1,"name":"Build","conclusion":"failure","runner_id":4,"steps":[{"name":"Fastlane upload to TestFlight","status":"completed","conclusion":"success"},{"name":"x","status":"completed","conclusion":"failure"}]}]
        """)
        guard case .uploadedThenFailed = found else { return XCTFail("\(found)") }
    }

    func testARepairedCertificateIsNotBlamed() throws {
        func job(repair: String) -> String {
            """
            [{"id":1,"name":"Build","conclusion":"failure","runner_id":4,"steps":[{"name":"Check certificates after a failed build","conclusion":"\(repair)"},{"name":"Build again after fixing certificates","conclusion":"failure"}],
            "annotations":[{"annotation_level":"failure","message":"No valid distribution certificate found. Automated renewal is off"}]}]
            """
        }
        let expired = FailureReader.shared.explanation(of: "CertificateExpired", app: "Trio")
        XCTAssertEqual(try outcome("failure", job(repair: "failure")), .failed(expired, startingAgainMayHelp: false))
        XCTAssertNotEqual(try outcome("failure", job(repair: "success")), .failed(expired, startingAgainMayHelp: false))
    }

    func testStoppedByAPersonOrWithNothingToDo() throws {
        func job(_ who: String) -> String {
            #"[{"id":1,"name":"Build","conclusion":"cancelled","annotations":[{"annotation_level":"failure","message":"The run was canceled by @"# + who + #"."}]}]"#
        }
        XCTAssertEqual(try outcome("cancelled", job("someone")), .cancelled)
        XCTAssertEqual(try outcome("cancelled", job("github-actions[bot]")), .nothingToBuild)
    }
}
