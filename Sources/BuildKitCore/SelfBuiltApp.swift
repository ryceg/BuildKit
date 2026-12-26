import Foundation

/// An app people build for themselves in their own fork, and how its builds are found and started.
public struct SelfBuiltApp: Sendable, Equatable {
    /// The app as its users call it.
    public let name: String
    /// The repository people fork.
    public let upstream: RepositoryName
    /// The build workflow's file under .github/workflows.
    public let workflowFile: String
    /// The branch a build is started on.
    public var branch: String

    public init(name: String, upstream: RepositoryName, workflowFile: String, branch: String = "main") {
        self.name = name
        self.upstream = upstream
        self.workflowFile = workflowFile
        self.branch = branch
    }

    public static let trio = SelfBuiltApp(
        name: "Trio", upstream: RepositoryName(owner: "nightscout", name: "Trio"), workflowFile: "build_trio.yml")
    public static let loop = SelfBuiltApp(
        name: "Loop", upstream: RepositoryName(owner: "LoopKit", name: "LoopWorkspace"), workflowFile: "build_loop.yml")
    public static let loopFollow = SelfBuiltApp(
        name: "LoopFollow", upstream: RepositoryName(owner: "loopandlearn", name: "LoopFollow"), workflowFile: "build_LoopFollow.yml")
    public static let loopCaregiver = SelfBuiltApp(
        name: "LoopCaregiver", upstream: RepositoryName(owner: "LoopKit", name: "LoopCaregiver"),
        workflowFile: "build_loopcaregiver.yml", branch: "dev")

    /// Workflows that may write the Apple certificate or Match-Secrets, which all of a person's apps share.
    /// Only one of them may run at a time, whichever app it belongs to.
    static let sharedWorkflowFiles: Set<String> = Set(
        [trio, loop, loopFollow, loopCaregiver].map(\.workflowFile)
            + ["build_loop_auto.yml", "validate_secrets.yml", "add_identifiers.yml", "create_certs.yml"])
}

/// A repository on GitHub. Only names GitHub itself allows can be made from text, as they become part of an address.
public struct RepositoryName: Sendable, Hashable, CustomStringConvertible {
    public let owner: String
    public let name: String

    init(owner: String, name: String) {
        self.owner = owner
        self.name = name
    }

    /// - Parameter fullName: "owner/name".
    public init?(_ fullName: String) {
        let parts = fullName.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 2, Self.allowed(parts[0], extra: "-_"), Self.allowed(parts[1], extra: "-_."),
              parts[1] != ".", parts[1] != ".." else { return nil }
        self.init(owner: parts[0], name: parts[1])
    }

    public var description: String { "\(owner)/\(name)" }

    /// GitHub treats names that differ only in case as the same.
    func isSame(as other: RepositoryName) -> Bool { description.lowercased() == other.description.lowercased() }

    private static func allowed(_ part: String, extra: String) -> Bool {
        (1 ... 100).contains(part.count)
            && part.unicodeScalars.allSatisfy { $0.isASCII && (CharacterSet.alphanumerics.contains($0) || extra.unicodeScalars.contains($0)) }
    }
}
