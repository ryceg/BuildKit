import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// What the person types at GitHub to sign this phone in.
public struct DeviceCode: Sendable, Equatable {
    public let userCode: String
    public let expiresAt: Date
    let deviceCode: String
    let interval: TimeInterval

    /// Always GitHub's own page, whatever the answer said.
    public static let page = URL(string: "https://github.com/login/device")!
}

/// Signs in to GitHub with a device code, which needs no secret in the app, and keeps the sign-in fresh.
public actor GitHubSession {
    public typealias Sleep = @Sendable (TimeInterval) async throws -> Void

    private static let renewBefore: TimeInterval = 5 * 60

    private let clientID: String
    private let store: any TokenStore
    private let transport: any HTTPTransport
    private let now: @Sendable () -> Date
    private let sleep: Sleep
    private var renewing: Task<GitHubTokens, Error>?
    /// Goes up with each sign-in and sign-out, so that a renewal which ends after one does not undo it.
    private var generation = 0

    public init(
        clientID: String, store: any TokenStore, transport: any HTTPTransport,
        now: @escaping @Sendable () -> Date = { Date() },
        sleep: @escaping Sleep = { try await Task.sleep(nanoseconds: UInt64($0 * 1_000_000_000)) }
    ) {
        self.clientID = clientID
        self.store = store
        self.transport = transport
        self.now = now
        self.sleep = sleep
    }

    /// A wait is turned into whole nanoseconds, which stops the app when it does not fit.
    private static func clamped(_ interval: TimeInterval) -> TimeInterval { min(max(interval, 1), 300) }

    public func isSignedIn() throws -> Bool { try store.load() != nil }

    public func signOut() throws {
        generation += 1
        renewing = nil
        try store.clear()
    }

    public func requestCode() async throws -> DeviceCode {
        // offline_access asks for a short-lived token that can be renewed, rather than one that never ends.
        let answer = try await post("login/device/code", ["client_id": clientID, "scope": "offline_access"])
        guard let device = answer.deviceCode, let user = answer.userCode else {
            throw answer.error == nil ? BuildKitError.unavailable : BuildKitError.signInUnavailable
        }
        return DeviceCode(
            userCode: user, expiresAt: now().addingTimeInterval(answer.expiresIn ?? 900),
            deviceCode: device, interval: Self.clamped(answer.interval ?? 5))
    }

    /// Waits until the person has entered the code. Cancel the task to stop waiting.
    public func waitForSignIn(_ code: DeviceCode) async throws {
        var interval = code.interval
        while now() < code.expiresAt {
            try await sleep(interval)
            let answer: SignInAnswer
            do {
                answer = try await post("login/oauth/access_token", [
                    "client_id": clientID, "device_code": code.deviceCode,
                    "grant_type": "urn:ietf:params:oauth:grant-type:device_code",
                ])
            } catch BuildKitError.unavailable {
                // The person is in the browser, so iOS may have cut the app's connection.
                continue
            }
            // Someone who pressed Cancel is not signed in by an answer already on its way.
            try Task.checkCancellation()
            if let tokens = tokens(from: answer) {
                generation += 1
                renewing = nil
                try store.save(tokens)
                return
            }
            switch answer.error {
            case "authorization_pending", nil: break
            case "slow_down": interval = Self.clamped(max(answer.interval ?? 0, interval + 5))
            case "expired_token": throw BuildKitError.signInExpired
            case "access_denied": throw BuildKitError.signInDeclined
            default: throw BuildKitError.signInUnavailable
            }
        }
        throw BuildKitError.signInExpired
    }

    func accessToken() async throws -> String {
        if let renewing { return try await renewing.value.accessToken }
        guard let tokens = try store.load() else { throw BuildKitError.notSignedIn }
        guard let expiresAt = tokens.expiresAt, expiresAt.timeIntervalSince(now()) < Self.renewBefore else { return tokens.accessToken }
        guard let refreshToken = tokens.refreshToken else { throw BuildKitError.notSignedIn }

        // GitHub accepts a refresh token once, so everyone who asks meanwhile waits for this one renewal.
        let started = generation
        let task = Task { try await self.renew(refreshToken, generation: started) }
        renewing = task
        return try await task.value.accessToken
    }

    private func renew(_ refreshToken: String, generation started: Int) async throws -> GitHubTokens {
        defer { if generation == started { renewing = nil } }
        let answer = try await post("login/oauth/access_token", [
            "client_id": clientID, "grant_type": "refresh_token", "refresh_token": refreshToken,
        ])
        guard generation == started else { throw BuildKitError.notSignedIn }
        guard let renewed = tokens(from: answer) else {
            guard answer.error != nil else { throw BuildKitError.unavailable }
            throw BuildKitError.notSignedIn
        }
        try store.save(renewed)
        return renewed
    }

    private func tokens(from answer: SignInAnswer) -> GitHubTokens? {
        guard let token = answer.accessToken else { return nil }
        return GitHubTokens(
            accessToken: token, refreshToken: answer.refreshToken,
            expiresAt: answer.expiresIn.map { now().addingTimeInterval($0) })
    }

    private struct SignInAnswer: Decodable {
        var deviceCode: String?
        var userCode: String?
        var interval: TimeInterval?
        var expiresIn: TimeInterval?
        var accessToken: String?
        var refreshToken: String?
        var error: String?
    }

    private func post(_ path: String, _ form: [String: String]) async throws -> SignInAnswer {
        var request = URLRequest(url: URL(string: "https://github.com/\(path)")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let unreserved = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
        request.httpBody = Data(form.sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: unreserved) ?? "")" }
            .joined(separator: "&").utf8)
        let (data, _) = try await transport.answer(to: request)
        // GitHub answers a refusal with a body that names it, whatever the status.
        guard let answer = try? GitHubJSON.decoder().decode(SignInAnswer.self, from: data) else { throw BuildKitError.unavailable }
        return answer
    }
}

enum GitHubJSON {
    static func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
