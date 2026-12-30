import Foundation

nonisolated enum TideglassLinkAPI {
    private struct RemoteLink: Decodable {
        let url: String
    }

    static func fetch(at server: URL) async throws -> URL {
        let endpoint = server.appending(path: "api/link")
        var request = URLRequest(url: endpoint)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 2

        let (data, response) = try await TideglassBackendConfiguration.session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard http.statusCode == 200,
              let link = try? JSONDecoder().decode(RemoteLink.self, from: data) else {
            throw URLError(.badServerResponse)
        }
        guard let url = URL(string: link.url, encodingInvalidCharacters: false),
              url.scheme?.lowercased() == "https", url.host?.isEmpty == false,
              url.user == nil, url.password == nil else {
            throw URLError(.badServerResponse)
        }
        return url
    }
}
