#if os(macOS)
@testable import BuildKitCore
@testable import BuildKitUI
import SwiftUI
import XCTest

private struct NoStore: TokenStore {
    func load() -> GitHubTokens? { nil }
    func save(_: GitHubTokens) {}
    func clear() {}
}

/// Draws each screen with made-up data, to SCREENS_DIR when it is set.
@available(macOS 13, *)
@MainActor
final class ScreenTests: XCTestCase {
    func testEveryScreenDraws() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let fork = RepositoryName("someone/Trio")!
        func run(_ status: String) throws -> BuildRun {
            try GitHubJSON.decoder().decode(BuildRun.self, from: Data(
                "{\"id\":7,\"status\":\"\(status)\",\"created_at\":\"2027-01-01T00:00:00Z\",\"html_url\":\"https://github.com/someone/Trio\"}".utf8))
        }
        let noMac = BuildOutcome.failed(FailureReader.shared.explanation(of: "GitHubHadNoMac", app: "Trio"), startingAgainMayHelp: true)
        let screens: [(String, BuildKitModel.Phase, Double)] = [
            ("signed-out", .signedOut, 60),
            ("code", .enteringCode(DeviceCode(userCode: "WDJB-MJHT", expiresAt: now, deviceCode: "d", interval: 5)), 25),
            ("not-connected", .notConnected, 25),
            ("choosing", .choosing([fork, RepositoryName("someone/Trio-dev")!]), 25),
            ("no-mac", .ready(fork, try run("completed"), noMac), 8),
            ("waiting", .ready(fork, try run("queued"), .waitingForMac), 8),
            ("expired", .ready(fork, nil, nil), -1),
        ]
        for (name, phase, days) in screens {
            let model = BuildKitModel(
                configuration: .init(app: .trio, installedBranch: "main", expiresAt: now.addingTimeInterval(days * 86400)),
                kit: BuildKit(app: .trio, clientID: "Iv-made-up", store: NoStore()), phase: phase)
            let renderer = ImageRenderer(content: BuildKitContent(model: model, now: now).padding().frame(width: 390).background(Color.white)
                .environment(\.colorScheme, .light))
            renderer.scale = 2
            let image = try XCTUnwrap(renderer.cgImage, name)
            if let folder = ProcessInfo.processInfo.environment["SCREENS_DIR"] {
                let png = try XCTUnwrap(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))
                try png.write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(name).png"))
            }
        }
    }
}
#endif
