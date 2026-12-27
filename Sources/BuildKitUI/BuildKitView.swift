#if canImport(SwiftUI)
import BuildKitCore
import SwiftUI

/// The whole kit as one screen: push it from the host app's settings.
public struct BuildKitView: View {
    @StateObject private var model: BuildKitModel

    public init(configuration: BuildKitConfiguration) {
        _model = StateObject(wrappedValue: BuildKitModel(configuration: configuration))
    }

    public var body: some View {
        ScrollView { BuildKitContent(model: model).padding() }
            .navigationTitle("App Build")
            .task { await model.follow() }
    }
}

struct BuildKitContent: View {
    @ObservedObject var model: BuildKitModel
    var now = Date()
    @Environment(\.openURL) private var openURL

    private var app: String { model.configuration.app.name }
    private var branch: String { model.configuration.app.branch }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let expiresAt = model.configuration.expiresAt { expiry(BuildExpiry(expiresAt: expiresAt)) }
            phase
            if let notice = model.notice {
                Text(notice).font(.callout).foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .alert("Build the \(branch) version?", isPresented: $model.asksAboutBranch) {
            Button("Cancel", role: .cancel) {}
            Button("Build \(branch)") { Task { await model.startBuild() } }
        } message: {
            Text("We cannot tell which version of \(app) you have now. If it is not \(branch), this build will replace it with a different one.")
        }
        .alert(
            "This may cancel your Apple certificates",
            isPresented: Binding(get: { model.asksAboutCertificates != nil }, set: { if !$0 { model.asksAboutCertificates = nil } }),
            presenting: model.asksAboutCertificates
        ) { _ in
            Button("Cancel", role: .cancel) {}
            Button("Build anyway", role: .destructive) { Task { await model.startBuild(certificatesMayBeCancelled: true) } }
        } message: { risk in
            Text("\(words(for: risk)) Your other apps would then need new certificates before their next build.")
        }
    }

    private func words(for risk: CertificateRisk) -> String {
        switch risk {
        case .everyBuild: return "Your fork is set to replace every certificate on each build."
        case .onceExpired: return "Your fork is set to replace every certificate once yours has expired."
        case .unknown: return "We could not read whether your fork is set to replace every certificate."
        }
    }

    private func expiry(_ expiry: BuildExpiry) -> some View {
        let days = expiry.daysLeft(at: now)
        let urgency = expiry.urgency(at: now)
        return VStack(alignment: .leading, spacing: 4) {
            switch urgency {
            case .expired: Text("This copy of \(app) has expired").font(.headline)
            default: Text(days == 1 ? "1 day left" : "\(days) days left").font(.title2.bold())
            }
            Text("This copy stops opening on \(expiry.expiresAt.formatted(date: .long, time: .omitted)).")
            if urgency == .soon { Text("Make a new build soon.") }
            if urgency == .urgent { Text("Make a new build now. GitHub can take several tries.").bold() }
        }
    }

    @ViewBuilder private var phase: some View {
        switch model.phase {
        case .loading:
            ProgressView("Asking GitHub")
        case .signedOut:
            Text("Sign in to GitHub to see your builds and start a new one from here.")
            Button("Sign in to GitHub") { model.signIn() }.buttonStyle(.borderedProminent)
        case let .enteringCode(code):
            Text("Enter this code on GitHub, then come back here:")
            Text(code.userCode).font(.system(.largeTitle, design: .monospaced).bold()).textSelection(.enabled)
            Button("Copy the code and open GitHub") {
                copy(code.userCode)
                openURL(DeviceCode.page)
            }.buttonStyle(.borderedProminent)
            Button("Cancel") { model.cancelSignIn() }
        case .notConnected:
            Text("We found no fork of \(app) that is connected. Connect yours on GitHub, then check again.")
            if model.configuration.usesNocturne {
                Text("This connects Nocturne's GitHub app. Nocturne can then see and start your builds, and add or replace your secrets and variables. It cannot read your secrets.")
                    .font(.footnote).foregroundColor(.secondary)
            }
            Button("Connect my fork") { openURL(model.configuration.installPage) }.buttonStyle(.borderedProminent)
            Button("Check again") { Task { await model.refresh() } }
            signOut
        case let .choosing(repositories):
            Text("Which fork do you build \(app) from?")
            ForEach(repositories, id: \.self) { name in
                Button(name.description) { Task { await model.choose(name) } }.buttonStyle(.bordered)
            }
            signOut
        case let .ready(repository, run, outcome):
            ready(repository, run, outcome)
        case let .stopped(words):
            Text(words)
            Button("Try again") { Task { await model.refresh() } }
            signOut
        }
    }

    @ViewBuilder private func ready(_ repository: RepositoryName, _ run: BuildRun?, _ outcome: BuildOutcome?) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Latest build").font(.headline)
            if let run {
                words(for: outcome)
                Text("Started \(run.createdAt.formatted(date: .abbreviated, time: .shortened)) in \(repository.description)")
                    .font(.footnote).foregroundColor(.secondary)
                if run.htmlUrl.scheme == "https" { Link("Open it on GitHub", destination: run.htmlUrl) }
            } else {
                Text("No build has been made in \(repository.description) yet.")
            }
        }
        Text("A new build is made from the \(branch) branch of \(repository.description).")
            .font(.footnote).foregroundColor(.secondary)
        Button("Start a new build") { Task { await model.startPressed() } }
            .buttonStyle(.borderedProminent)
            .disabled(model.isWorking || run?.isGoing == true)
        Button("Check again") { Task { model.notice = nil; await model.refresh() } }
        signOut
    }

    @ViewBuilder private func words(for outcome: BuildOutcome?) -> some View {
        switch outcome {
        case .waitingForMac: Text("Waiting for GitHub to lend a Mac. If none is free, this build stops after about 15 minutes.")
        case .running: Text("Being built now.")
        case .succeeded: Text("The build finished. Look for it in TestFlight.")
        case .nothingToBuild: Text("There was nothing new to build.")
        case .cancelled: Text("The build was stopped.")
        case let .uploadedThenFailed(why): explanation(why, otherwise: "The build reached Apple, and something after that failed.")
        case let .failed(why, again):
            explanation(why, otherwise: "The build failed.")
            if again { Text("Your setup is fine. Starting again may be all it needs.").bold() }
        case nil: EmptyView()
        }
    }

    @ViewBuilder private func explanation(_ why: FailureExplanation?, otherwise: String) -> some View {
        Text(why?.title ?? otherwise).font(.title3.bold())
        if let why {
            Text(why.explanation)
            ForEach(Array(why.steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline) {
                    Text("\(index + 1).")
                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.text)
                        if let link = step.link, link.href.scheme == "https" { Link(link.label, destination: link.href) }
                    }
                }
            }
        }
    }

    private var signOut: some View {
        Button("Sign out of GitHub") { Task { await model.signOut() } }.font(.footnote)
    }

    private func copy(_ text: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = text
        #elseif canImport(AppKit)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        #endif
    }
}
#endif
