import Foundation

nonisolated enum TideglassSessionAPI {
    struct Payload: Decodable, Sendable {
        let token: String
        let userTrust: String
        let encryptedEndpoint: String
    }

    enum Failure: Error {
        case unavailable
        case invalidResponse
    }

    static func fetch(at baseURL: URL) async throws -> Payload {
        var request = URLRequest(url: baseURL.appending(path: "api/v1/session"))
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 12

        let (data, response) = try await TideglassBackendConfiguration.session.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw Failure.unavailable
        }
        guard let payload = try? JSONDecoder().decode(Payload.self, from: data),
              !payload.token.isEmpty,
              !payload.userTrust.isEmpty,
              !payload.encryptedEndpoint.isEmpty else {
            throw Failure.invalidResponse
        }
        return payload
    }

    @MainActor
    static func hydrateSecretsFromBackendIfPossible() async {
        guard let baseURL = TideglassBackendConfiguration.baseURL() else { return }
        guard let payload = try? await fetch(at: baseURL) else { return }
        VesperTrustPins.vesperApplyRemotePins(token: payload.token, userTrust: payload.userTrust)
        VesperLockedPayload.vesperApplyRemoteEndpoint(payload.encryptedEndpoint)
    }
}
