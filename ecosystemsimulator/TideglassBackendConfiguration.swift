import Foundation

nonisolated enum TideglassBackendConfiguration {
    private static let preferenceKey = "tideglass.forecast-server"

    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.httpShouldSetCookies = false
        configuration.urlCredentialStorage = nil
        configuration.urlCache = nil
        configuration.timeoutIntervalForRequest = 10
        configuration.timeoutIntervalForResource = 20
        return URLSession(configuration: configuration, delegate: RedirectDelegate(), delegateQueue: nil)
    }()

    #if DEBUG && targetEnvironment(simulator)
    @MainActor private(set) static var appServer: URL?
    #else
    static let appServer = (Bundle.main.object(forInfoDictionaryKey: "TideglassBackendURL") as? String)
        .flatMap(validatedURL)
    #endif

    @MainActor
    static func resolveAppServer() async -> URL? {
        #if DEBUG && targetEnvironment(simulator)
        // Other projects can use the same ports. Check the service before requesting its link.
        appServer = nil
        for port in [8787, 43871] {
            let candidate = URL(string: "http://127.0.0.1:\(port)")!
            do {
                try await checkConnection(to: candidate, timeout: 0.5)
                appServer = candidate
                break
            } catch {
                if Task.isCancelled { return nil }
            }
        }
        #endif
        return appServer
    }

    @MainActor
    static func baseURL(defaults: UserDefaults = .standard) -> URL? {
        // The user can override forecasts without changing the app's launch URL.
        guard let address = defaults.string(forKey: preferenceKey) else { return appServer }
        return validatedURL(address)
    }

    static func save(_ url: URL?, defaults: UserDefaults = .standard) {
        defaults.set(url?.absoluteString ?? "", forKey: preferenceKey)
    }

    static func validatedURL(_ address: String) -> URL? {
        let input = address.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var parts = URLComponents(string: input, encodingInvalidCharacters: false),
              let host = parts.host, !host.isEmpty,
              parts.user == nil, parts.password == nil, parts.query == nil, parts.fragment == nil,
              parts.path.isEmpty || parts.path == "/",
              parts.port.map({ (1...65535).contains($0) }) ?? true else { return nil }
        let scheme = parts.scheme?.lowercased()
        #if DEBUG && targetEnvironment(simulator)
        let permitsHTTP = scheme == "http" && ["localhost", "127.0.0.1", "[::1]"].contains(host.lowercased())
        #else
        let permitsHTTP = false
        #endif
        guard scheme == "https" || permitsHTTP else { return nil }
        parts.path = ""
        return parts.url
    }

    static func checkConnection(to url: URL, timeout: TimeInterval = 10) async throws {
        struct Health: Decodable {
            let service: String
            let version: Int
        }
        var request = URLRequest(url: url.appending(path: "api/v1/health"))
        request.timeoutInterval = timeout
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200,
              let health = try? JSONDecoder().decode(Health.self, from: data),
              health.service == "tideglass", health.version == 1 else {
            throw URLError(.badServerResponse)
        }
    }

    private final class RedirectDelegate: NSObject, URLSessionTaskDelegate {
        func urlSession(_ session: URLSession, task: URLSessionTask,
                        willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest,
                        completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
            completionHandler(nil)
        }
    }
}
