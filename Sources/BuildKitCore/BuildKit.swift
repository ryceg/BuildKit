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
    case needsCertificateAgreement
    /// The workflow is switched off on GitHub.
    case workflowDisabled
}

/// Finds a person's own copy of a self-built app on GitHub, follows its builds and starts new ones.
public actor BuildKit {
    /// How long GitHub may take to list a run that was just started.
    static let listedWithin: TimeInterval = 60
    private static let maxPages = 5
    private static let maxForksRead = 20
    private static let maxAnnotatedJobs = 3

    public nonisolated let app: SelfBuiltApp
    public nonisolated let session: GitHubSession
    private let client: GitHubClient
    private let now: @Sendable () -> Date
    private var askedAt: Date?

    public init(
        app: SelfBuiltApp, clientID: String, store: any TokenStore,
        transport: any HTTPTransport = URLSessionTransport(), now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.app = app
        self.now = now
        session = GitHubSession(clientID: clientID, store: store, transport: transport, now: now)
        client = GitHubClient(session: session, transport: transport)
    }

    /// The person's forks of the app. Empty when the GitHub App is not installed on one.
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

    /// The latest build, or nil when there has been none.
    public func latestBuild(in repository: RepositoryName) async throws -> BuildRun? {
        let runs: Runs = try await client.get("repos/\(repository)/actions/workflows/\(app.workflowFile)/runs?per_page=1")
        return runs.workflowRuns.first
    }

    /// What a build is doing, or came to and why.
    public func outcome(of run: BuildRun, in repository: RepositoryName) async throws -> BuildOutcome {
        if run.succeeded { return .succeeded }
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
        if let askedAt, now().timeIntervalSince(askedAt) < Self.listedWithin { return .justStarted }
        // Set before the first wait, so that a second tap finds it.
        askedAt = now()
        do {
            if let refusal = try await reasonNotToStart(repository, agreed: certificatesMayBeCancelled) {
                askedAt = nil
                return refusal
            }
        } catch {
            askedAt = nil
            throw error
        }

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

        // The person's other apps share the certificate, so their repositories are looked at too.
        let others = try await accessible().compactMap { RepositoryName($0.fullName) }.filter { !$0.isSame(as: repository) }
        for name in [repository] + others {
            do {
                let runs: Runs = try await client.get("repos/\(name)/actions/runs?per_page=30")
                if let going = runs.workflowRuns.first(where: {
                    $0.isGoing && $0.workflowFile.map(SelfBuiltApp.sharedWorkflowFiles.union([app.workflowFile]).contains) == true
                }) { return .alreadyRunning(name, going) }
            } catch BuildKitError.notFound where name != repository {
                // Another repository with Actions switched off.
            }
        }

        if !agreed, try await mayCancelCertificates(repository) { return .needsCertificateAgreement }
        return nil
    }

    /// Whether FORCE_NUKE_CERTS is on, or cannot be told to be off: it cancels every certificate on each build.
    private func mayCancelCertificates(_ repository: RepositoryName) async throws -> Bool {
        do {
            let variable: Variable = try await client.get("repos/\(repository)/actions/variables/FORCE_NUKE_CERTS")
            return variable.value.lowercased() == "true"
        } catch BuildKitError.notFound {
            // An organisation can set it for all its repositories, which is not seen here.
            let read: Repository = try await client.get("repos/\(repository)")
            return read.owner?.type != "User"
        } catch BuildKitError.notAllowed {
            return true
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
        let owner: Owner?
        let permissions: Permissions?
        let parent: Origin?
        let source: Origin?
    }
}
