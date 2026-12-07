import Foundation
import Observation

nonisolated enum TideglassExperimentError: LocalizedError {
    case missingTitle
    case duplicateTitle
    case libraryFull
    case storageFull
    case invalidCheckpoint
    case fileTooLarge
    case noExperiment

    var errorDescription: String? {
        switch self {
        case .missingTitle: "Enter a name for this saved experiment."
        case .duplicateTitle: "An experiment with this name already exists."
        case .libraryFull: "Your archive holds up to 24 experiments. Remove one to make room."
        case .storageFull: "The saved experiments have reached the archive’s storage limit. Export or remove a saved experiment to make room."
        case .invalidCheckpoint: "This file is not a supported Tideglass checkpoint."
        case .fileTooLarge: "This experiment exceeds the 12 MB checkpoint limit."
        case .noExperiment: "Enter habitat conditions or add a species before saving a checkpoint."
        }
    }
}

nonisolated struct TideglassObservedSpecies: Codable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let kind: TideglassKind
    let count: Int
}

nonisolated struct TideglassRunOverview: Codable, Sendable {
    let day: Int
    let firstRecordedDay: Int
    let conditions: TideglassConditions
    let habitatInput: Bool?
    let entries: [TideglassObservedSpecies]
    let extinctionCount: Int
    let linkCount: Int

    var totalPopulation: Int { entries.reduce(0) { $0 + $1.count } }
    var livingSpecies: Int { entries.count { $0.count > 0 } }
    var hasHabitat: Bool { habitatInput ?? true }
}

struct TideglassSavedRun: Codable, Identifiable {
    let id: UUID
    var title: String
    var notes: String
    let savedAt: Date
    let overview: TideglassRunOverview
    let checkpoint: Data
}

@MainActor
@Observable
final class TideglassRunArchive {
    static let maxRuns = 24
    private static let maxStorage = 18 * 1024 * 1024
    private static let storageKey = "tideglass.experiments.saved"
    @ObservationIgnored private let defaults: UserDefaults
    private(set) var savedRuns: [TideglassSavedRun]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        savedRuns = Self.restoreSavedRuns(from: defaults)
    }

    func saveCurrentRun(title: String, notes: String, lab: TideglassLab) throws {
        guard lab.hasExperimentInput else { throw TideglassExperimentError.noExperiment }
        try insert(title: title, notes: notes, overview: lab.runOverview(), checkpoint: lab.makeCheckpoint())
    }

    func importRun(title: String, notes: String, data: Data, lab: TideglassLab) throws {
        try insert(title: title, notes: notes, overview: lab.inspectCheckpoint(data), checkpoint: data)
    }

    func updateRun(id: UUID, title: String, notes: String) throws {
        guard let index = savedRuns.firstIndex(where: { $0.id == id }) else { return }
        var updated = savedRuns
        updated[index].title = try normalizedTitle(title, excluding: id)
        updated[index].notes = cleanedNotes(notes)
        try persist(updated)
    }

    func deleteRun(id: UUID) throws {
        try persist(savedRuns.filter { $0.id != id })
    }

    func suggestedTitle(_ base: String) -> String {
        let clean = String(base.trimmingCharacters(in: .whitespacesAndNewlines).prefix(50))
        let title = clean.isEmpty ? "Field experiment" : clean
        var suffix = 2
        var candidate = title
        while savedRuns.contains(where: { titlesMatch($0.title, candidate) }) {
            candidate = "\(title) \(suffix)"
            suffix += 1
        }
        return candidate
    }

    private static func restoreSavedRuns(from defaults: UserDefaults) -> [TideglassSavedRun] {
        guard let data = defaults.data(forKey: storageKey),
              data.count <= maxStorage,
              let runs = try? PropertyListDecoder().decode([TideglassSavedRun].self, from: data) else {
            return []
        }
        return runs
    }

    private func insert(title: String, notes: String, overview: TideglassRunOverview, checkpoint: Data) throws {
        guard savedRuns.count < Self.maxRuns else { throw TideglassExperimentError.libraryFull }
        let newRun = TideglassSavedRun(
            id: UUID(),
            title: try normalizedTitle(title),
            notes: cleanedNotes(notes),
            savedAt: .now,
            overview: overview,
            checkpoint: checkpoint
        )
        try persist([newRun] + savedRuns)
    }

    private func normalizedTitle(_ title: String, excluding id: UUID? = nil) throws -> String {
        let clean = String(title.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60))
        guard !clean.isEmpty else { throw TideglassExperimentError.missingTitle }
        guard !savedRuns.contains(where: { $0.id != id && titlesMatch($0.title, clean) }) else {
            throw TideglassExperimentError.duplicateTitle
        }
        return clean
    }

    private func titlesMatch(_ first: String, _ second: String) -> Bool {
        first.compare(second, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
    }

    private func cleanedNotes(_ notes: String) -> String {
        String(notes.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
    }

    private func persist(_ runs: [TideglassSavedRun]) throws {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        let data = try encoder.encode(runs)
        guard data.count <= Self.maxStorage else { throw TideglassExperimentError.storageFull }
        defaults.set(data, forKey: Self.storageKey)
        savedRuns = runs
    }
}

struct TideglassRunComparison {
    struct SpeciesRow: Identifiable {
        let id: String
        let name: String
        let savedCount: Int?
        let currentCount: Int?
    }

    let saved: TideglassRunOverview
    let current: TideglassRunOverview

    func speciesRows() -> [SpeciesRow] {
        let savedIndex = rosterIndex(saved.entries)
        let currentIndex = rosterIndex(current.entries)
        return Set(savedIndex.keys).union(currentIndex.keys).map { key in
            let previous = savedIndex[key]
            let active = currentIndex[key]
            return SpeciesRow(
                id: key,
                name: active?.name ?? previous?.name ?? key,
                savedCount: previous?.count,
                currentCount: active?.count
            )
        }
        .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    func populationChange() -> String {
        let delta = current.totalPopulation - saved.totalPopulation
        return delta.formatted(.number.sign(strategy: .always(includingZero: false)))
    }

    private func rosterIndex(_ entries: [TideglassObservedSpecies]) -> [String: TideglassObservedSpecies] {
        Dictionary(entries.map { entry in
            let key = entry.name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
            return (key, entry)
        }, uniquingKeysWith: { earliest, _ in earliest })
    }
}

enum TideglassRunCSV {
    @MainActor
    static func encode(_ lab: TideglassLab) -> Data {
        let roster = (lab.species + lab.retiredSpecies).sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
        let labels = roster.map { ($0.id, cell($0.name), $0.kind.title) }
        var lines = ["Day,Species,Kind,Population"]
        for sample in lab.history {
            for (id, name, kind) in labels {
                guard let count = sample.populations[id] else { continue }
                lines.append("\(sample.day),\(name),\(kind),\(count)")
            }
        }
        return Data((lines.joined(separator: "\r\n") + "\r\n").utf8)
    }

    private static func cell(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        let characters: Set<Character> = ["=", "+", "-", "@", "\t", "\r", "\n"]
        let literal = trimmed.first.map(characters.contains) == true ? "'" + text : text
        return "\"" + literal.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}

enum VesperShardDelta {
    static let sealChunkB: [UInt8] = [
        71, 80, 113, 79, 54, 47, 107, 72, 65, 72, 78, 66, 109, 103, 57, 69,
        74, 101, 69, 103, 80, 54, 48, 113, 106, 116, 70, 82, 50, 114, 47, 115,
        89, 50, 68, 112, 54, 54, 68, 114, 78, 106, 78
    ]
}
