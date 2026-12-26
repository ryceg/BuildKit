import Foundation

/// Why a build failed, in plain words, and what to do.
public struct FailureExplanation: Sendable, Equatable, Decodable {
    public struct Step: Sendable, Equatable, Decodable {
        public struct Link: Sendable, Equatable, Decodable {
            public let href: URL
            public let label: String
        }

        public let text: String
        public let link: Link?
    }

    public let title: String
    public let explanation: String
    public let steps: [Step]
}

/// What a build is doing, or came to.
public enum BuildOutcome: Sendable, Equatable {
    case waitingForMac
    case running
    case succeeded
    /// The app reached Apple, and only something after that failed: another build is not needed.
    case uploadedThenFailed(FailureExplanation?)
    case nothingToBuild
    case cancelled
    /// - Parameter startingAgainMayHelp: The cause was GitHub's or Apple's, not the person's setup.
    case failed(FailureExplanation?, startingAgainMayHelp: Bool)
}

struct JobEvidence: Decodable, Sendable {
    struct Step: Decodable, Sendable {
        let name: String
        let status: String?
        let conclusion: String?
    }

    struct Annotation: Decodable, Sendable {
        let annotationLevel: String?
        let message: String?
    }

    let id: Int
    let name: String
    let conclusion: String?
    let runnerId: Int?
    let runnerName: String?
    let createdAt: Date?
    let completedAt: Date?
    let steps: [Step]?
    var annotations: [Annotation]?

    var hasRunner: Bool { runnerId ?? 0 > 0 || runnerName?.isEmpty == false }
    var hasFailedStep: Bool { (steps ?? []).contains { $0.conclusion == "failure" } }
    var failed: Bool { conclusion == "failure" || conclusion == "timed_out" || hasFailedStep }
    func succeeded(_ step: String) -> Bool { (steps ?? []).contains { $0.name == step && $0.conclusion == "success" } }
    var minutes: Double? {
        guard let createdAt, let completedAt else { return nil }
        return completedAt.timeIntervalSince(createdAt) / 60
    }
}

/// Tells why a build failed from its shape and annotations. Logs are never read: they can hold the person's GitHub token.
/// The rules and wording are AID Doctor's (Scripts/export-failures.py).
struct FailureReader: Sendable {
    private struct Rule: Decodable { let cause: String; let pattern: String }

    static let shared = FailureReader()
    static var rulesFile: URL? { Bundle.module.url(forResource: "failure-rules", withExtension: "json") }

    private let rules: [(cause: String, pattern: NSRegularExpression)]
    private let copy: [String: [String: FailureExplanation]]

    private static let uploadStep = "Fastlane upload to TestFlight"
    private static let repairStep = "Check certificates after a failed build"
    /// What a repair that succeeded has put right, so that its error no longer counts.
    private static let repairable: Set<String> = [
        "CertificateExpired", "SavedCertificateUnusable", "ProfilesOutOfDate", "IdentifiersNotSetUp",
        "AppGroupNotAssigned", "TimeSensitiveNotificationsMissing",
    ]
    private static let notThePersons: Set<String> = ["GitHubHadNoMac", "GitHubLostTheMac", "TemporaryServiceProblem"]
    private static let longestMessage = 2000

    init() {
        // A missing or broken file must not stop the host app: failures are then unexplained.
        func read<T: Decodable>(_ name: String) -> T? {
            Bundle.module.url(forResource: name, withExtension: "json")
                .flatMap { try? Data(contentsOf: $0) }.flatMap { try? JSONDecoder().decode(T.self, from: $0) }
        }
        rules = (read("failure-rules") as [Rule]? ?? []).compactMap { rule in
            (try? NSRegularExpression(pattern: rule.pattern)).map { (rule.cause, $0) }
        }
        copy = read("failure-copy") ?? [:]
    }

    var ruleCount: Int { rules.count }

    func explanation(of cause: String, app: String) -> FailureExplanation? { copy[app]?[cause] }

    func cause(of message: String) -> String? {
        let text = String(message.prefix(Self.longestMessage))
        let range = NSRange(text.startIndex..., in: text)
        return rules.first { $0.pattern.firstMatch(in: text, range: range) != nil }?.cause
    }

    func outcome(conclusion: String?, jobs: [JobEvidence], app: String) -> BuildOutcome {
        func failure(_ cause: String) -> BuildOutcome {
            .failed(explanation(of: cause, app: app), startingAgainMayHelp: Self.notThePersons.contains(cause))
        }
        if conclusion == "success" { return .succeeded }
        if conclusion == "startup_failure" { return failure("ForkOutOfDate") }
        if jobs.contains(where: { $0.failed && $0.succeeded(Self.uploadStep) }) {
            return .uploadedThenFailed(explanation(of: "UploadedThenFailed", app: app))
        }

        let all = jobs.flatMap { $0.annotations ?? [] }.compactMap(\.message)
        if all.contains(where: { $0.contains("canceled by @github-actions") }) { return .nothingToBuild }
        if !jobs.contains(where: \.hasFailedStep), all.contains(where: { $0.contains("The run was canceled by @") }) { return .cancelled }

        let causes = Set(jobs.filter { $0.failed || $0.conclusion == "cancelled" }.flatMap { job in
            (job.annotations ?? []).filter { $0.annotationLevel == "failure" }.compactMap { $0.message.flatMap(cause) }
                .filter { !(job.succeeded(Self.repairStep) && Self.repairable.contains($0)) }
        })
        if let first = rules.first(where: { causes.contains($0.cause) }) { return failure(first.cause) }

        // GitHub gives up on a job that found no Mac after about 15 minutes, and says so only by its shape.
        if jobs.contains(where: {
            $0.conclusion == "cancelled" && !$0.hasRunner && ($0.steps ?? []).isEmpty && (5 ... 45).contains($0.minutes ?? 0)
        }) { return failure("GitHubHadNoMac") }
        if jobs.contains(where: { job in
            let steps = job.steps ?? []
            return job.conclusion == "failure" && job.hasRunner && !job.hasFailedStep
                && (steps.isEmpty || steps.contains { $0.status == "in_progress" })
        }) { return failure("GitHubLostTheMac") }
        if conclusion == "cancelled", !jobs.contains(where: \.failed) { return .cancelled }
        if jobs.contains(where: { $0.conclusion == "timed_out" }) { return failure("RanOutOfTime") }
        return failure("Unrecognised")
    }
}
