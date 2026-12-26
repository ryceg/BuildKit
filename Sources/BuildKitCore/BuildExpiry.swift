import Foundation

/// When the installed copy of the app stops opening. The host app passes the date, as each already works out its own.
public struct BuildExpiry: Sendable, Equatable {
    public enum Urgency: Sendable, Equatable {
        case fine
        /// Time to make a new build.
        case soon
        /// Ten days or fewer: GitHub may take several tries to find a Mac.
        case urgent
        case expired
    }

    public static let soonWithinDays = 30
    public static let urgentWithinDays = 10

    public let expiresAt: Date

    public init(expiresAt: Date) { self.expiresAt = expiresAt }

    /// Whole days left, rounded down; negative once it has passed.
    public func daysLeft(at now: Date = Date()) -> Int {
        // Clamped, as a host may pass Date.distantFuture for a build that does not expire.
        Int((expiresAt.timeIntervalSince(now) / 86400).rounded(.down).clamped(to: -100_000 ... 100_000))
    }

    public func urgency(at now: Date = Date()) -> Urgency {
        if now >= expiresAt { return .expired }
        let days = daysLeft(at: now)
        if days <= Self.urgentWithinDays { return .urgent }
        return days <= Self.soonWithinDays ? .soon : .fine
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double { Swift.min(Swift.max(self, range.lowerBound), range.upperBound) }
}
