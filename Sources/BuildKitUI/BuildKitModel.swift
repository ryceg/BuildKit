#if canImport(SwiftUI)
import BuildKitCore
import SwiftUI

/// What the host app tells the kit about itself.
public struct BuildKitConfiguration: Sendable {
    public var app: SelfBuiltApp
    /// The GitHub App's public client ID. Device sign-in must be switched on in its settings.
    public var clientID: String
    /// The GitHub App's name in its address: github.com/apps/{slug}.
    public var appSlug: String
    /// When the installed copy stops opening; nil when the host does not know.
    public var expiresAt: Date?

    /// Uses Nocturne's GitHub App, the one AID Doctor uses, unless given another. A client ID is public, not a secret.
    public init(
        app: SelfBuiltApp, clientID: String = "Iv23liRrZnlhxbzTZR9e", appSlug: String = "nocturne-aid-builder", expiresAt: Date?
    ) {
        self.app = app
        self.clientID = clientID
        self.appSlug = appSlug
        self.expiresAt = expiresAt
    }

    var installPage: URL {
        URL(string: "https://github.com/apps")!.appendingPathComponent(appSlug).appendingPathComponent("installations/new")
    }
}

@MainActor
public final class BuildKitModel: ObservableObject {
    enum Phase: Equatable {
        case loading
        case signedOut
        case enteringCode(DeviceCode)
        case notConnected
        case choosing([RepositoryName])
        case ready(RepositoryName, BuildRun?, BuildOutcome?)
        case stopped(String)
    }

    @Published var phase: Phase
    @Published var notice: String?
    @Published var isWorking = false
    @Published var asksAboutCertificates = false

    let configuration: BuildKitConfiguration
    private let kit: BuildKit
    private let defaults: UserDefaults
    private var signingIn: Task<Void, Never>?
    private var repositoryKey: String { "BuildKit.repository.\(configuration.app.name)" }

    public convenience init(configuration: BuildKitConfiguration) {
        self.init(configuration: configuration, store: KeychainTokenStore(clientID: configuration.clientID))
    }

    init(
        configuration: BuildKitConfiguration, store: any TokenStore, transport: any HTTPTransport = URLSessionTransport(),
        defaults: UserDefaults = .standard, phase: Phase = .loading
    ) {
        self.configuration = configuration
        self.defaults = defaults
        self.phase = phase
        kit = BuildKit(app: configuration.app, clientID: configuration.clientID, store: store, transport: transport)
    }

    func refresh() async {
        if case .enteringCode = phase { return }
        do {
            guard try await kit.session.isSignedIn() else { phase = .signedOut; return }
            let repository: RepositoryName
            if let kept = defaults.string(forKey: repositoryKey).flatMap(RepositoryName.init) {
                repository = kept
            } else {
                let found = try await kit.repositories()
                guard let only = found.first else { phase = .notConnected; return }
                guard found.count == 1 else { phase = .choosing(found); return }
                repository = only
                defaults.set(only.description, forKey: repositoryKey)
            }
            let run = try await kit.latestBuild(in: repository)
            var outcome: BuildOutcome?
            if let run { outcome = try await kit.outcome(of: run, in: repository) }
            phase = .ready(repository, run, outcome)
        } catch BuildKitError.notFound {
            // Renamed away, deleted or disconnected: look for it afresh next time.
            defaults.removeObject(forKey: repositoryKey)
            phase = .notConnected
        } catch BuildKitError.notSignedIn {
            phase = .signedOut
        } catch is CancellationError {
        } catch {
            // What is on the screen already stays there.
            if case .ready = phase { notice = Self.words(for: error) } else { phase = .stopped(Self.words(for: error)) }
        }
    }

    /// While a build is going, looks again every half minute for as long as the screen is open.
    func follow() async {
        await refresh()
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: 30_000_000_000)
            if Task.isCancelled { return }
            if case let .ready(_, run?, _) = phase, run.isGoing { await refresh() }
        }
    }

    func signIn() {
        signingIn?.cancel()
        notice = nil
        signingIn = Task {
            do {
                let code = try await kit.session.requestCode()
                phase = .enteringCode(code)
                try await kit.session.waitForSignIn(code)
                phase = .loading
                await refresh()
            } catch is CancellationError {
            } catch {
                phase = .signedOut
                notice = Self.words(for: error)
            }
        }
    }

    func cancelSignIn() {
        signingIn?.cancel()
        phase = .signedOut
    }

    func signOut() async {
        do {
            try await kit.session.signOut()
            defaults.removeObject(forKey: repositoryKey)
            phase = .signedOut
        } catch { notice = Self.words(for: error) }
    }

    func choose(_ repository: RepositoryName) async {
        defaults.set(repository.description, forKey: repositoryKey)
        phase = .loading
        await refresh()
    }

    func startBuild(certificatesMayBeCancelled: Bool = false) async {
        guard case let .ready(repository, _, _) = phase, !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        do {
            switch try await kit.startBuild(in: repository, certificatesMayBeCancelled: certificatesMayBeCancelled) {
            case .started: notice = "We asked GitHub for a new build. It can take a minute to show here."
            case .unknown: notice = "GitHub did not answer, so the build may or may not have started. Check again in a minute."
            case .justStarted: notice = "A build was asked for a moment ago. Check again in a minute."
            case let .alreadyRunning(name, _):
                notice = name == repository
                    ? "Something is already running for this app. Wait for it to finish."
                    : "\(name.name) is running something that uses the same Apple certificate. Wait for it to finish."
            case .workflowDisabled: notice = "The build is switched off on GitHub. Open Actions in your fork and switch it on."
            case .needsCertificateAgreement: asksAboutCertificates = true
            }
        } catch is CancellationError {
        } catch { notice = Self.words(for: error) }
    }

    static func words(for error: Error) -> String {
        switch error as? BuildKitError {
        case .notSignedIn: return "GitHub asks you to sign in again."
        case .signInDeclined: return "The sign-in was declined on GitHub."
        case .signInExpired: return "The code ran out. Ask for a new one."
        case .signInUnavailable: return "Signing in to GitHub is not set up in this app."
        case .notFound: return "GitHub could not find your fork."
        case .notAllowed: return "GitHub did not allow this. Check that your fork is connected."
        case .busy: return "GitHub asks us to wait. Try again in a while."
        case .storage: return "Your sign-in could not be kept on this phone."
        case .unavailable, nil: return "GitHub did not answer. Try again in a moment."
        }
    }
}
#endif
