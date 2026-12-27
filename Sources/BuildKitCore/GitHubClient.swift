import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Calls GitHub's API as the signed-in person. The token only ever goes to api.github.com.
struct GitHubClient: Sendable {
    static let host = "api.github.com"

    let session: GitHubSession
    let transport: any HTTPTransport

    func get<T: Decodable>(_ path: String, as _: T.Type = T.self) async throws -> T {
        let data = try await send("GET", path, body: nil)
        guard let value = try? GitHubJSON.decoder().decode(T.self, from: data) else { throw BuildKitError.unavailable }
        return value
    }

    func post(_ path: String, _ body: [String: String]) async throws {
        _ = try await send("POST", path, body: try JSONEncoder().encode(body))
    }

    private func send(_ method: String, _ path: String, body: Data?) async throws -> Data {
        // The host app names the workflow file, which may not fit in an address.
        guard var url = URL(string: "https://\(Self.host)/\(path)") else { throw BuildKitError.notFound }
        let token = try await session.accessToken()
        for _ in 0 ..< 2 {
            var request = URLRequest(url: url)
            request.httpMethod = method
            request.httpBody = body
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
            request.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
            request.setValue("BuildKit", forHTTPHeaderField: "User-Agent")
            let (data, response) = try await transport.answer(to: request)
            switch response.statusCode {
            case 200 ..< 300: return data
            case 301, 302, 307, 308:
                // A renamed repository. Only reads are followed, and only within the API.
                guard method == "GET", let location = response.value(forHTTPHeaderField: "Location"),
                      let next = URL(string: location, relativeTo: url)?.absoluteURL,
                      next.scheme == "https", next.host == Self.host, next.port == nil else { throw BuildKitError.unavailable }
                url = next
            case 401: throw BuildKitError.notSignedIn
            case 429: throw BuildKitError.busy
            case 403:
                let spent = response.value(forHTTPHeaderField: "x-ratelimit-remaining") == "0"
                    || response.value(forHTTPHeaderField: "Retry-After") != nil
                throw spent ? BuildKitError.busy : BuildKitError.notAllowed
            case 404: throw BuildKitError.notFound
            // 422 and the like: GitHub understood and refused.
            case 400 ..< 500: throw BuildKitError.notAllowed
            default: throw BuildKitError.unavailable
            }
        }
        throw BuildKitError.unavailable
    }
}
