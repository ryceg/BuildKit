import Foundation

/// One run of a workflow, as GitHub has it.
public struct BuildRun: Sendable, Equatable, Decodable {
    public let id: Int
    public let status: String
    public let conclusion: String?
    public let createdAt: Date
    public let htmlUrl: URL
    let path: String?

    public var isGoing: Bool { status != "completed" }
    public var succeeded: Bool { conclusion == "success" }

    /// The workflow's file name. GitHub may add "@branch" to the path.
    var workflowFile: String? {
        path?.split(separator: "@").first?.split(separator: "/").last.map(String.init)
    }
}

/// What became of asking for a build.
public enum StartResult: Sendable, Equatable {
    case started
    /// GitHub did not answer: it may have started. Look at the latest build before asking again.
    case unknown
    /// This, or something else that uses the same Apple certificate, is already running.
    case alreadyRunning(RepositoryName, BuildRun)
    /// One was asked for a moment ago, and GitHub may not list it yet.
    case justStarted
    /// The build would, or may, cancel the Apple certificates of all the person's apps. Ask them, then start with their agreement.
    case needsCertificateAgreement(CertificateRisk)
    /// The workflow is switched off on GitHub.
    case workflowDisabled
}

/// When a build cancels the Apple certificates that all of a person's apps share.
public enum CertificateRisk: Sendable, Equatable {
    /// FORCE_NUKE_CERTS is on.
    case everyBuild
    /// ENABLE_NUKE_CERTS is on: once no valid one is left.
    case onceExpired
    /// The settings could not all be read.
    case unknown
}

/// Which repositories a build is being asked for, or was a moment ago. Shared by every `BuildKit` in the app, so
/// that opening the screen again does not forget a build that GitHub does not list yet.
final class StartLog: @unchecked Sendable {
    static let shared = StartLog()
    private let lock = NSLock()
    private var asking: Set<String> = []
    private var asked: [String: Date] = [:]

    private func locked<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    /// False when one is being asked for, or was less than `within` ago.
    func begin(_ repository: RepositoryName, at now: Date, within: TimeInterval) -> Bool {
        let key = repository.description.lowercased()
        return locked {
            if asking.contains(key) { return false }
            if let last = asked[key], now.timeIntervalSince(last) < within { return false }
            asking.insert(key)
            return true
        }
    }

    /// - Parameter asked: When GitHub was asked; nil when it was not, or refused.
    func end(_ repository: RepositoryName, asked date: Date?) {
        let key = repository.description.lowercased()
        locked {
            asking.remove(key)
            asked[key] = date
        }
    }
}

/// Finds a person's own copy of a self-built app on GitHub, follows its builds and starts new ones.
public actor BuildKit {
    /// How long GitHub may take to list a run that was just started.
    static let listedWithin: TimeInterval = 60
    private static let maxPages = 5
    private static let maxForksRead = 20
    private static let maxAnnotatedJobs = 3
    /// How far back to look past runs that found nothing to build.
    private static let maxRunsRead = 5

    public nonisolated let app: SelfBuiltApp
    public nonisolated let session: GitHubSession
    private let client: GitHubClient
    private let now: @Sendable () -> Date
    private let starts: StartLog

    public init(
        app: SelfBuiltApp, clientID: String, store: any TokenStore,
        transport: any HTTPTransport = URLSessionTransport(), now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.init(app: app, clientID: clientID, store: store, transport: transport, now: now, starts: .shared)
    }

    init(
        app: SelfBuiltApp, clientID: String, store: any TokenStore, transport: any HTTPTransport,
        now: @escaping @Sendable () -> Date, starts: StartLog
    ) {
        self.app = app
        self.now = now
        self.starts = starts
        session = GitHubSession(clientID: clientID, store: store, transport: transport, now: now)
        client = GitHubClient(session: session, transport: transport)
    }

    /// Who is signed in, as GitHub calls them.
    public func signedInOwner() async throws -> String {
        let user: User = try await client.get("user")
        return user.login
    }

    /// The forks of the app the person can build in. Some may be another's, whom they help: ask before using one
    /// whose owner is not `signedInOwner`. Empty when the GitHub App is not installed on one.
    public func repositories() async throws -> [RepositoryName] {
        // A list does not say what a repository was forked from, so each is read. Those that kept the name come first.
        let forks = try await accessible().filter { $0.fork && $0.permissions?.push == true }
        let kept = forks.filter { $0.name.lowercased() == app.upstream.name.lowercased() }
        let renamed = forks.filter { $0.name.lowercased() != app.upstream.name.lowercased() }
        var found: [RepositoryName] = []
        for fork in (kept + renamed).prefix(Self.maxForksRead) {
            guard let name = RepositoryName(fork.fullName) else { continue }
            let read: Repository = try await client.get("repos/\(name)")
            let origins = [read.parent, read.source].compactMap { $0.flatMap { RepositoryName($0.fullName) } }
            if origins.contains(where: app.upstream.isSame) { found.append(name) }
        }
        return found
    }

    /// The latest build and what it came to, or nil when there has been none. Scheduled runs that found nothing to
    /// build are looked past, as they would hide a build that failed before them.
    public func latestBuild(in repository: RepositoryName) async throws -> (run: BuildRun, outcome: BuildOutcome)? {
        let runs: Runs = try await client.get(
            "repos/\(repository)/actions/workflows/\(app.workflowFile)/runs?per_page=\(Self.maxRunsRead)")
        var newest: (run: BuildRun, outcome: BuildOutcome)?
        for run in runs.workflowRuns {
            let outcome = try await outcome(of: run, in: repository)
            if outcome != .nothingToBuild { return (run, outcome) }
            newest = newest ?? (run, outcome)
        }
        return newest
    }

    /// What a build is doing, or came to and why.
    public func outcome(of run: BuildRun, in repository: RepositoryName) async throws -> BuildOutcome {
        let answer: Jobs = try await client.get("repos/\(repository)/actions/runs/\(run.id)/jobs?per_page=100")
        var jobs = answer.jobs
        if run.isGoing {
            let left = jobs.filter { $0.conclusion == nil }
            return !left.isEmpty && left.allSatisfy { !$0.hasRunner } ? .waitingForMac : .running
        }
        let ended = jobs.indices.filter { ["failure", "cancelled", "timed_out"].contains(jobs[$0].conclusion) }
        for index in ended.prefix(Self.maxAnnotatedJobs) {
            do {
                jobs[index].annotations = try await client.get("repos/\(repository)/check-runs/\(jobs[index].id)/annotations?per_page=100")
            } catch BuildKitError.notFound {
                // A job that never started may have none.
            }
        }
        return FailureReader.shared.outcome(conclusion: run.conclusion, jobs: jobs, app: app.name)
    }

    /// Asks GitHub to make a new build. Never asks twice by itself.
    /// - Parameter certificatesMayBeCancelled: Whether the person agreed to that, after `needsCertificateAgreement`.
    public func startBuild(in repository: RepositoryName, certificatesMayBeCancelled: Bool = false) async throws -> StartResult {
        // Before the first wait, so that a second tap finds it.
        guard starts.begin(repository, at: now(), within: Self.listedWithin) else { return .justStarted }
        var askedAt: Date?
        defer { starts.end(repository, asked: askedAt) }
        if let refusal = try await reasonNotToStart(repository, agreed: certificatesMayBeCancelled) { return refusal }

        askedAt = now()
        do {
            try await client.post("repos/\(repository)/actions/workflows/\(app.workflowFile)/dispatches", ["ref": app.branch])
            return .started
        } catch BuildKitError.unavailable {
            return .unknown
        } catch is CancellationError {
            // The request may have gone out already.
            return .unknown
        } catch {
            askedAt = nil
            throw error
        }
    }

    private func reasonNotToStart(_ repository: RepositoryName, agreed: Bool) async throws -> StartResult? {
        let workflow: Workflow = try await client.get("repos/\(repository)/actions/workflows/\(app.workflowFile)")
        guard workflow.state == "active" else { return .workflowDisabled }

        // The owner's other apps share the certificate, so their copies are looked at too: forks, or private copies.
        // Someone else's use another certificate.
        let others = try await accessible().filter { $0.fork || $0.private == true }
            .compactMap { RepositoryName($0.fullName) }
            .filter { $0.owner.lowercased() == repository.owner.lowercased() && !$0.isSame(as: repository) }
        for name in [repository] + others {
            do {
                let runs: Runs = try await client.get("repos/\(name)/actions/runs?per_page=30")
                if let going = runs.workflowRuns.first(where: {
                    $0.isGoing && $0.workflowFile.map(SelfBuiltApp.sharedWorkflowFiles.union([app.workflowFile]).contains) == true
                }) { return .alreadyRunning(name, going) }
            } catch BuildKitError.notFound where name != repository {
                // Another repository with Actions switched off.
            } catch BuildKitError.notAllowed where name != repository {
                // One the GitHub App may not read says nothing about this one.
            }
        }

        if !agreed, let risk = try await certificateRisk(repository) { return .needsCertificateAgreement(risk) }
        return nil
    }

    private func certificateRisk(_ repository: RepositoryName) async throws -> CertificateRisk? {
        do {
            if try await isOn("FORCE_NUKE_CERTS", in: repository) { return .everyBuild }
            if try await isOn("ENABLE_NUKE_CERTS", in: repository) { return .onceExpired }
        } catch BuildKitError.notAllowed {
            return .unknown
        }
        // An organisation can set them for all its repositories, which is not seen here.
        let read: Repository = try await client.get("repos/\(repository)")
        return read.owner?.type == "User" ? nil : .unknown
    }

    private func isOn(_ variable: String, in repository: RepositoryName) async throws -> Bool {
        do {
            let read: Variable = try await client.get("repos/\(repository)/actions/variables/\(variable)")
            return read.value.lowercased() == "true"
        } catch BuildKitError.notFound {
            return false
        }
    }

    /// Every repository the person let the GitHub App see.
    private func accessible() async throws -> [Repository] {
        let installations: Installations = try await client.get("user/installations?per_page=100")
        var all: [Repository] = []
        for installation in installations.installations {
            for page in 1 ... Self.maxPages {
                let answer: Repositories = try await client.get(
                    "user/installations/\(installation.id)/repositories?per_page=100&page=\(page)")
                all += answer.repositories
                if answer.repositories.count < 100 { break }
            }
        }
        return all
    }

    private struct User: Decodable { let login: String }
    private struct Installations: Decodable { let installations: [Installation] }
    private struct Installation: Decodable { let id: Int }
    private struct Repositories: Decodable { let repositories: [Repository] }
    private struct Runs: Decodable { let workflowRuns: [BuildRun] }
    private struct Jobs: Decodable { let jobs: [JobEvidence] }
    private struct Workflow: Decodable { let state: String }
    private struct Variable: Decodable { let value: String }
    private struct Origin: Decodable { let fullName: String }
    private struct Owner: Decodable { let type: String }
    private struct Permissions: Decodable { let push: Bool? }
    private struct Repository: Decodable {
        let name: String
        let fullName: String
        let fork: Bool
        let `private`: Bool?
        let owner: Owner?
        let permissions: Permissions?
        let parent: Origin?
        let source: Origin?
    }
}
