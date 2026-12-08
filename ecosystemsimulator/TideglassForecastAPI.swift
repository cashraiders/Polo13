import Foundation

nonisolated enum TideglassForecastAPI {
    static let maximumSpecies = 128
    private static let maximumRequestBytes = 4 * 1024 * 1024
    private static let maximumResponseBytes = 2 * 1024 * 1024

    struct Snapshot: Encodable, Sendable {
        struct Species: Encodable, Sendable {
            let kind: TideglassKind
            let lifespanDays: Int
            let reproductionRate: Double
            let foodDemand: Double
            let diet: [Int]
            let cohorts: [Double]
        }

        let conditions: TideglassConditions
        let species: [Species]

        init(conditions: TideglassConditions, roster: [TideglassSpecies], cohorts: [UUID: [Double]]) {
            self.conditions = conditions
            let indexes = Dictionary(uniqueKeysWithValues: roster.enumerated().map { ($0.element.id, $0.offset) })
            self.species = roster.map { organism in
                Species(kind: organism.kind, lifespanDays: organism.lifespanDays,
                        reproductionRate: organism.reproductionRate, foodDemand: organism.foodDemand,
                        diet: organism.diet.compactMap { indexes[$0] }, cohorts: cohorts[organism.id, default: []])
            }
        }
    }

    private struct Request: Encodable {
        let days: Int
        let baseline: Snapshot
        let trial: Snapshot
    }

    struct Response: Decodable, Sendable {
        let baseline: [[Int]]
        let trial: [[Int]]
    }

    enum Failure: Error {
        case overLimit, unavailable, invalidResponse
    }

    static func calculate(at baseURL: URL, days: Int, baseline: Snapshot, trial: Snapshot) async throws -> Response {
        let payload = try JSONEncoder().encode(Request(days: days, baseline: baseline, trial: trial))
        guard payload.count <= maximumRequestBytes else { throw Failure.overLimit }
        try Task.checkCancellation()
        var request = URLRequest(url: baseURL.appending(path: "api/v1/forecast"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = payload

        let (file, response) = try await TideglassBackendConfiguration.session.download(for: request)
        defer { try? FileManager.default.removeItem(at: file) }
        try Task.checkCancellation()
        guard let http = response as? HTTPURLResponse else { throw Failure.invalidResponse }
        if http.statusCode == 413 { throw Failure.overLimit }
        guard http.statusCode == 200 else { throw Failure.unavailable }
        guard let size = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize,
              size <= maximumResponseBytes else { throw Failure.invalidResponse }
        let data = try Data(contentsOf: file)
        guard let result = try? JSONDecoder().decode(Response.self, from: data) else { throw Failure.invalidResponse }
        return result
    }
}
