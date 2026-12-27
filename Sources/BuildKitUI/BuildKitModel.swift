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
    /// The branch the installed copy was built from. New builds start on it, so that nobody is sent a different
    /// version than the one they run. Nil when the host does not know: the person is asked before `app.branch` is built.
    public var installedBranch: String?
    /// When the installed copy stops opening; nil when the host does not know.
    public var expiresAt: Date?

    public static let nocturneSlug = "nocturne-aid-builder"
    var usesNocturne: Bool { appSlug == Self.nocturneSlug }

    /// Uses Nocturne's GitHub App, the one AID Doctor uses, unless given another. A client ID is public, not a secret.
    public init(
        app: SelfBuiltApp, installedBranch: String?, expiresAt: Date?,
        clientID: String = "Iv23liRrZnlhxbzTZR9e", appSlug: String = Self.nocturneSlug
    ) {
        self.app = app
        self.installedBranch = installedBranch
        if let installedBranch { self.app.branch = installedBranch }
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
    @Published var asksAboutCertificates: CertificateRisk?
    @Published var asksAboutBranch = false

    let configuration: BuildKitConfiguration
    private let kit: BuildKit
    private let defaults: UserDefaults
    private var signingIn: Task<Void, Never>?
    /// Goes up when the person signs in or out or chooses, so that an answer to an earlier question changes nothing.
    private var generation = 0
    /// After a start: the run that was the latest then, and until when to look for a newer one.
    private var expecting: (after: Int?, until: Date)?
    /// One for each app and client ID, as GitHub renews a sign-in once only: two screens must not both try.
    private static var kits: [String: BuildKit] = [:]
    private var repositoryKey: String { "BuildKit.repository.\(configuration.app.name)" }

    public convenience init(configuration: BuildKitConfiguration) {
        let app = configuration.app
        let key = [configuration.clientID, app.upstream.description, app.workflowFile, app.branch].joined(separator: " ")
        let kit = Self.kits[key] ?? BuildKit(
            app: app, clientID: configuration.clientID, store: KeychainTokenStore(clientID: configuration.clientID))
        Self.kits[key] = kit
        self.init(configuration: configuration, kit: kit)
    }

    init(
        configuration: BuildKitConfiguration, kit: BuildKit, defaults: UserDefaults = .standard, phase: Phase = .loading
    ) {
        self.configuration = configuration
        self.defaults = defaults
        self.phase = phase
        self.kit = kit
    }

    func refresh() async {
        if case .enteringCode = phase { return }
        let asked = generation
        do {
            let signedIn = try await kit.session.isSignedIn()
            guard generation == asked else { return }
            guard signedIn else { phase = .signedOut; return }
            let repository: RepositoryName
            if let kept = defaults.string(forKey: repositoryKey).flatMap(RepositoryName.init) {
                repository = kept
            } else {
                let found = try await kit.repositories()
                let owner = try await kit.signedInOwner()
                guard generation == asked else { return }
                guard let only = found.first else { phase = .notConnected; return }
                // Someone else's fork, which the person helps with, is never chosen for them.
                guard found.count == 1, only.owner.lowercased() == owner.lowercased() else { phase = .choosing(found); return }
                repository = only
                defaults.set(only.description, forKey: repositoryKey)
            }
            let latest = try await kit.latestBuild(in: repository)
            guard generation == asked else { return }
            if let expecting, let latest, latest.run.id != expecting.after {
                self.expecting = nil
                notice = nil
            }
            phase = .ready(repository, latest?.run, latest?.outcome)
        } catch _ where generation != asked {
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

    /// While a build is going, or one was just asked for, looks again every half minute for as long as the screen is open.
    func follow() async {
        await refresh()
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: 30_000_000_000)
            if Task.isCancelled { return }
            if let until = expecting?.until, until < Date() { expecting = nil }
            guard case let .ready(_, run, _) = phase else { continue }
            if run?.isGoing == true || expecting != nil { await refresh() }
        }
    }

    func signIn() {
        signingIn?.cancel()
        generation += 1
        notice = nil
        signingIn = Task {
            do {
                let code = try await kit.session.requestCode()
                try Task.checkCancellation()
                phase = .enteringCode(code)
                try await kit.session.waitForSignIn(code)
                try Task.checkCancellation()
                phase = .loading
                await refresh()
            } catch _ where Task.isCancelled {
            } catch {
                phase = .signedOut
                notice = Self.words(for: error)
            }
        }
    }

    func cancelSignIn() {
        signingIn?.cancel()
        generation += 1
        phase = .signedOut
    }

    func signOut() async {
        generation += 1
        expecting = nil
        notice = nil
        do {
            try await kit.session.signOut()
            defaults.removeObject(forKey: repositoryKey)
            phase = .signedOut
        } catch { notice = Self.words(for: error) }
    }

    func choose(_ repository: RepositoryName) async {
        generation += 1
        defaults.set(repository.description, forKey: repositoryKey)
        phase = .loading
        await refresh()
    }

    /// What the button does: asks first when it is not known which version the person runs.
    func startPressed() async {
        if configuration.installedBranch == nil { asksAboutBranch = true } else { await startBuild() }
    }

    func startBuild(certificatesMayBeCancelled: Bool = false) async {
        guard case let .ready(repository, run, _) = phase, !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        do {
            let result = try await kit.startBuild(in: repository, certificatesMayBeCancelled: certificatesMayBeCancelled)
            if [.started, .unknown, .justStarted].contains(result) {
                // GitHub lists a new run within a minute or so.
                expecting = (after: run?.id, until: Date().addingTimeInterval(5 * 60))
            }
            switch result {
            case .started: notice = "We asked GitHub for a new build. It can take a minute to show here."
            case .unknown: notice = "GitHub did not answer, so the build may or may not have started. Check again in a minute."
            case .justStarted: notice = "A build was asked for a moment ago. Check again in a minute."
            case let .alreadyRunning(name, _):
                notice = name == repository
                    ? "Something is already running for this app. Wait for it to finish."
                    : "\(name.name) is running something that uses the same Apple certificate. Wait for it to finish."
            case .workflowDisabled: notice = "The build is switched off on GitHub. Open Actions in your fork and switch it on."
            case let .needsCertificateAgreement(risk): asksAboutCertificates = risk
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
