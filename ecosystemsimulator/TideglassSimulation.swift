import Foundation
import Observation
import CryptoKit

nonisolated enum TideglassKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case plant
    case insect
    case animal

    var id: Self { self }
    var title: String { rawValue.capitalized }

    var icon: String {
        switch self {
        case .plant: "leaf.fill"
        case .insect: "ladybug.fill"
        case .animal: "pawprint.fill"
        }
    }

    fileprivate var preferredTemperature: Double {
        switch self {
        case .plant: 19
        case .insect: 24
        case .animal: 18
        }
    }

    fileprivate var foodValue: Double {
        switch self {
        case .plant: 4.5
        case .insect: 1.8
        case .animal: 5
        }
    }
}

nonisolated struct TideglassConditions: Codable, Equatable, Sendable {
    var temperature: Double = 0
    var rainfall: Double = 0
    var fertility: Double = 0
    var shelter: Double = 0

    fileprivate var bounded: Self {
        Self(
            temperature: temperature.tideglassLimited(to: -10...45),
            rainfall: rainfall.tideglassLimited(to: 0...150),
            fertility: fertility.tideglassLimited(to: 0...100),
            shelter: shelter.tideglassLimited(to: 0...100)
        )
    }
}

nonisolated struct TideglassSpecies: Codable, Equatable, Identifiable, Sendable {
    var id = UUID()
    var name = ""
    var kind: TideglassKind = .plant
    var startingPopulation = 40
    var lifespanDays = 90
    var reproductionRate = 0.08
    var foodDemand = 1.0
    var diet: [UUID] = []
}

nonisolated struct TideglassSample: Codable, Equatable, Identifiable, Sendable {
    var id: Int { day }
    let day: Int
    let populations: [UUID: Int]
    let observation: TideglassPopulationObservation?

    init(day: Int, populations: [UUID: Int], observation: TideglassPopulationObservation? = nil) {
        self.day = day
        self.populations = populations
        self.observation = observation
    }
}

nonisolated struct TideglassExtinction: Codable, Equatable, Identifiable, Sendable {
    var id = UUID()
    let speciesID: UUID
    let speciesName: String
    let day: Int
}

nonisolated struct TideglassForecastSample: Identifiable, Sendable {
    var id: Int { day }
    let day: Int
    let totalPopulation: Int
    let livingSpecies: Int
    let populations: [UUID: Int]

    init(day: Int, populations: [UUID: Int]) {
        self.day = day
        self.populations = populations
        totalPopulation = populations.values.reduce(0, +)
        livingSpecies = populations.values.count { $0 > 0 }
    }
}

nonisolated struct TideglassForecast: Sendable {
    let baseline: [TideglassForecastSample]
    let trial: [TideglassForecastSample]
    let sourceDescription: String?
}

nonisolated enum TideglassForecastError: LocalizedError {
    case experimentRequired
    case speciesUnavailable
    case invalidDuration

    var errorDescription: String? {
        switch self {
        case .experimentRequired: "Set the habitat and add a species to run a forecast."
        case .speciesUnavailable: "This species is no longer in the active roster."
        case .invalidDuration: "Forecasts can cover up to 366 days."
        }
    }
}

@Observable @MainActor
final class TideglassLab {
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var archiveVersion: UInt64 = 0
    private var archive: TideglassArchive
    private(set) var isAdvancing = false

    var day: Int { archive.day }
    var conditions: TideglassConditions { archive.conditions }
    var isHabitatConfigured: Bool { archive.habitatInput ?? true }
    var hasPopulationRecords: Bool { history.contains { !$0.populations.isEmpty } }
    var hasExperimentInput: Bool { isHabitatConfigured || hasPopulationRecords }
    var canAdvance: Bool { isHabitatConfigured && !species.isEmpty }
    var species: [TideglassSpecies] { archive.species }
    var retiredSpecies: [TideglassSpecies] { archive.retiredSpecies }
    var populations: [UUID: Int] { archive.history.last?.populations ?? [:] }
    var history: [TideglassSample] { archive.history }
    var extinctions: [TideglassExtinction] { archive.extinctions }
    var totalPopulation: Int { populations.values.reduce(0, +) }
    var livingSpeciesCount: Int { populations.values.count { $0 > 0 } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: TideglassArchive.storageKey),
           let restored = try? JSONDecoder().decode(TideglassArchive.self, from: data),
           restored.canRestore {
            if restored.isUntouchedLegacySeed {
                archive = .empty
                defaults.removeObject(forKey: TideglassArchive.storageKey)
            } else {
                archive = restored
            }
        } else {
            archive = .empty
        }
    }

    func advance(days: Int = 1) async {
        guard canAdvance, !isAdvancing, !Task.isCancelled else { return }
        let daysToRun = min(days, Int.max - day)
        guard daysToRun > 0 else { return }
        isAdvancing = true
        defer { isAdvancing = false }
        let previousVersion = archiveVersion
        guard let (updated, encoded) = await archive.advancing(by: daysToRun),
              !Task.isCancelled, previousVersion == archiveVersion else { return }
        applyArchive(updated, encoded: encoded)
    }

    func setConditions(_ conditions: TideglassConditions) {
        let bounded = conditions.bounded
        guard !isHabitatConfigured || bounded != archive.conditions else { return }
        var updated = archive
        updated.conditions = bounded
        updated.habitatInput = true
        replaceArchive(with: updated)
    }

    @discardableResult
    func saveSpecies(_ species: TideglassSpecies, currentPopulation: Int? = nil) -> Bool {
        let edited = tideglassCalibratedSpecies(species, availableFood: Set(self.species.map(\.id)))
        guard !edited.name.isEmpty,
              !self.species.contains(where: {
                  $0.id != edited.id && $0.name.compare(
                      edited.name,
                      options: [.caseInsensitive, .diacriticInsensitive]
                  ) == .orderedSame
              }) else { return false }

        var updated = archive
        if let index = updated.species.firstIndex(where: { $0.id == edited.id }) {
            let oldSpecies = updated.species[index]
            if oldSpecies == edited,
               currentPopulation == nil || currentPopulation == populations[edited.id] { return true }
            updated.species[index] = edited
            if day == 0 {
                if oldSpecies.startingPopulation != edited.startingPopulation {
                    updated.cohorts[edited.id] = TideglassArchive.seedCohorts(for: edited)
                } else if oldSpecies.lifespanDays != edited.lifespanDays,
                          let count = populations[edited.id], count > 0 {
                    updated.cohorts[edited.id] = TideglassArchive.seedCohorts(for: edited, count: count)
                }
            }
        } else {
            updated.retiredSpecies.removeAll { $0.id == edited.id }
            updated.species.append(edited)
            updated.cohorts[edited.id] = TideglassArchive.seedCohorts(for: edited)
        }
        let recordedPopulation = currentPopulation.map { updated.setPopulation($0, for: edited) } ?? false
        if !recordedPopulation { updated.recordDay() }
        replaceArchive(with: updated)
        return true
    }

    func removeSpecies(id: UUID) {
        guard let speciesToRetire = species.first(where: { $0.id == id }) else { return }
        var updated = archive
        updated.species.removeAll { $0.id == id }
        for index in updated.species.indices {
            updated.species[index].diet.removeAll { $0 == id }
        }
        updated.cohorts.removeValue(forKey: id)
        updated.retiredSpecies.append(speciesToRetire)
        updated.recordDay()
        replaceArchive(with: updated)
    }

    func setPopulation(_ population: Int, for id: UUID) {
        guard let species = species.first(where: { $0.id == id }) else { return }
        var updated = archive
        guard updated.setPopulation(population, for: species) else { return }
        replaceArchive(with: updated)
    }

    func reintroduceSpecies(id: UUID) {
        guard populations[id, default: 0] == 0,
              let returningSpecies = species.first(where: { $0.id == id }) else { return }
        setPopulation(returningSpecies.startingPopulation, for: id)
    }

    func restartTimeline() {
        replaceArchive(with: TideglassArchive(species: species, conditions: conditions, habitatInput: isHabitatConfigured))
    }

    func startNewExperiment() {
        replaceArchive(with: .empty)
    }

    func clearEcosystem() {
        replaceArchive(with: TideglassArchive(species: [], conditions: conditions, habitatInput: isHabitatConfigured))
    }

    func forecast(
        days: Int,
        conditions: TideglassConditions? = nil,
        speciesOverride: TideglassSpecies? = nil,
        populationOverride: Int? = nil
    ) async throws -> TideglassForecast {
        guard canAdvance else { throw TideglassForecastError.experimentRequired }
        guard (1...366).contains(days), day <= Int.max - days else {
            throw TideglassForecastError.invalidDuration
        }
        return try await archive.projection(
            days: days, conditions: conditions, speciesOverride: speciesOverride, populationOverride: populationOverride,
            baseURL: TideglassBackendConfiguration.baseURL(defaults: defaults)
        )
    }

    func runOverview() -> TideglassRunOverview {
        archive.overview
    }

    func makeCheckpoint() throws -> Data {
        let checkpoint = TideglassCheckpointEnvelope(format: 1, experiment: archive)
        let data = try JSONEncoder().encode(checkpoint)
        guard data.count <= TideglassCheckpointEnvelope.maximumBytes else {
            throw TideglassExperimentError.fileTooLarge
        }
        return data
    }

    func inspectCheckpoint(_ data: Data) throws -> TideglassRunOverview {
        try TideglassCheckpointEnvelope.read(data).overview
    }

    func restoreCheckpoint(_ data: Data) throws {
        try replaceArchive(with: TideglassCheckpointEnvelope.read(data))
    }

    private func replaceArchive(with updated: TideglassArchive) {
        applyArchive(updated, encoded: try? JSONEncoder().encode(updated))
    }

    private func applyArchive(_ updated: TideglassArchive, encoded: Data?) {
        if let encoded {
            defaults.set(encoded, forKey: TideglassArchive.storageKey)
        }
        archiveVersion &+= 1
        archive = updated
    }
}

nonisolated private func tideglassCalibratedSpecies(
    _ species: TideglassSpecies,
    availableFood: Set<UUID>
) -> TideglassSpecies {
    var edited = species
    edited.name = edited.name.trimmingCharacters(in: .whitespacesAndNewlines)
    edited.startingPopulation = min(1000, max(1, edited.startingPopulation))
    edited.lifespanDays = min(730, max(5, edited.lifespanDays))
    edited.reproductionRate = edited.reproductionRate.tideglassLimited(to: 0...0.4)
    edited.foodDemand = edited.foodDemand.tideglassLimited(to: 0.05...4)
    if edited.kind == .plant {
        edited.diet = []
    } else {
        var remainingFood = availableFood.subtracting([edited.id])
        edited.diet = edited.diet.filter { remainingFood.remove($0) != nil }
    }
    return edited
}

nonisolated private struct TideglassCheckpointEnvelope: Codable {
    static let maximumBytes = 12 * 1024 * 1024
    let format: Int
    let experiment: TideglassArchive

    static func read(_ data: Data) throws -> TideglassArchive {
        guard data.count <= maximumBytes else { throw TideglassExperimentError.fileTooLarge }
        guard let value = try? JSONDecoder().decode(Self.self, from: data),
              value.format == 1, value.experiment.canImport else {
            throw TideglassExperimentError.invalidCheckpoint
        }
        return value.experiment
    }
}

nonisolated private struct TideglassArchive: Codable, Sendable {
    static let storageKey = "tideglass.lab.archive"
    static let currentVersion = 1
    static let populationLimit = 25_000
    private static let retainedDays = 366
    private static let retainedExtinctions = 500

    var version = Self.currentVersion
    var day = 0
    var conditions: TideglassConditions
    var habitatInput: Bool?
    var species: [TideglassSpecies]
    var retiredSpecies: [TideglassSpecies] = []
    var cohorts: [UUID: [Double]]
    var history: [TideglassSample] = []
    var extinctions: [TideglassExtinction] = []

    var canRestore: Bool {
        guard version == Self.currentVersion, day >= 0, conditions == conditions.bounded,
              let latest = history.last, latest.day == day,
              habitatInput != false || day == 0 else { return false }
        let speciesIDs = Set(species.map(\.id))
        guard speciesIDs.count == species.count, speciesIDs == Set(cohorts.keys),
              species.allSatisfy({ (5...730).contains($0.lifespanDays) }),
              cohorts.values.allSatisfy({ ages in
                  ages.count <= 730 && ages.allSatisfy { $0.isFinite && $0 >= 0 }
                      && ages.reduce(0, +) < Double(Self.populationLimit) + 0.5
              }) else { return false }
        return latest.populations == roundedPopulations
    }

    var canImport: Bool {
        guard canRestore, (0...1_000_000_000).contains(day),
              (1...Self.retainedDays).contains(history.count),
              extinctions.count <= Self.retainedExtinctions else { return false }
        let firstDay = day - history.count + 1
        guard firstDay >= 0 else { return false }
        let allSpecies = species + retiredSpecies
        let knownIDs = Set(allSpecies.map(\.id))
        let activeIDs = Set(species.map(\.id))
        guard knownIDs.count == allSpecies.count,
              validImportedSpecies(activeIDs: activeIDs),
              extinctions.allSatisfy({ (0...day).contains($0.day) }) else { return false }
        return history.enumerated().allSatisfy { offset, sample in
            guard sample.day == firstDay + offset, sample.populations.allSatisfy({ id, count in
                knownIDs.contains(id) && (0...Self.populationLimit).contains(count)
            }) else { return false }
            return sample.observation?.matches(populations: sample.populations) ?? true
        }
    }

    var isUntouchedLegacySeed: Bool {
        guard habitatInput == nil, day == 0, species.count == 5, retiredSpecies.isEmpty,
              extinctions.isEmpty, history.count == 1,
              species.allSatisfy({ history[0].populations[$0.id] == $0.startingPopulation }) else {
            return false
        }
        let names = Dictionary(uniqueKeysWithValues: species.map { ($0.id, $0.name) })
        let climate = [conditions.temperature, conditions.rainfall, conditions.fertility, conditions.shelter]
            .map { String($0.bitPattern) }
            .joined(separator: "|")
        let organisms = species.sorted { $0.name < $1.name }.map { organism in
            let food = organism.diet.compactMap { names[$0] }.sorted().joined(separator: ",")
            return [
                organism.name, organism.kind.rawValue, String(organism.startingPopulation),
                String(organism.lifespanDays), String(organism.reproductionRate.bitPattern),
                String(organism.foodDemand.bitPattern), food
            ].joined(separator: "|")
        }
        let digest = SHA256.hash(data: Data(([climate] + organisms).joined(separator: "\n").utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
            == "eebd27b0ee3645f187f74c7a9892da40f6507b185c88f5d2b298ef9eda8558b3"
    }

    var forecastSample: TideglassForecastSample {
        TideglassForecastSample(day: day, populations: roundedPopulations)
    }

    var overview: TideglassRunOverview {
        let counts = history.last?.populations ?? [:]
        return TideglassRunOverview(
            day: day,
            firstRecordedDay: history.first?.day ?? day,
            conditions: conditions,
            habitatInput: habitatInput,
            entries: species.map { organism in
                TideglassObservedSpecies(
                    id: organism.id,
                    name: organism.name,
                    kind: organism.kind,
                    count: counts[organism.id, default: 0]
                )
            },
            extinctionCount: extinctions.count,
            linkCount: species.reduce(0) { $0 + $1.diet.count }
        )
    }

    private func validImportedSpecies(activeIDs: Set<UUID>) -> Bool {
        let names = Set(species.map { organism in
            organism.name.trimmingCharacters(in: .whitespacesAndNewlines)
                .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        })
        return names.count == species.count && species.allSatisfy { organism in
            !organism.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && (1...1_000).contains(organism.startingPopulation)
                && (0...0.4).contains(organism.reproductionRate)
                && (0.05...4).contains(organism.foodDemand)
                && organism.diet.count == Set(organism.diet).count
                && (organism.kind != .plant || organism.diet.isEmpty)
                && organism.diet.allSatisfy { $0 != organism.id && activeIDs.contains($0) }
        }
    }

    private var roundedPopulations: [UUID: Int] {
        cohorts.mapValues { Int($0.reduce(0, +).rounded()) }
    }

    init(species: [TideglassSpecies], conditions: TideglassConditions, habitatInput: Bool) {
        self.species = species
        self.conditions = conditions
        self.habitatInput = habitatInput
        cohorts = Dictionary(uniqueKeysWithValues: species.map { ($0.id, Self.seedCohorts(for: $0)) })
        recordDay()
    }

    static var empty: Self {
        Self(species: [], conditions: TideglassConditions(), habitatInput: false)
    }

    static func seedCohorts(for species: TideglassSpecies, count: Int? = nil) -> [Double] {
        let cohortSize = Double(count ?? species.startingPopulation) / Double(species.lifespanDays)
        return Array(repeating: cohortSize, count: species.lifespanDays)
    }

    @concurrent
    func advancing(by days: Int) async -> (TideglassArchive, Data?)? {
        var updated = self
        for _ in 0..<days {
            guard !Task.isCancelled else { return nil }
            updated.simulateNextDay()
        }
        guard !Task.isCancelled else { return nil }
        let encoded = try? JSONEncoder().encode(updated)
        return (updated, encoded)
    }

    @concurrent
    func projection(
        days: Int,
        conditions: TideglassConditions?,
        speciesOverride: TideglassSpecies?,
        populationOverride: Int?,
        baseURL: URL?
    ) async throws -> TideglassForecast {
        try Task.checkCancellation()
        var baseline = self
        var trial = self
        if let conditions { trial.conditions = conditions.bounded }
        if let speciesOverride {
            guard let index = trial.species.firstIndex(where: { $0.id == speciesOverride.id }) else {
                throw TideglassForecastError.speciesUnavailable
            }
            let organism = tideglassCalibratedSpecies(speciesOverride, availableFood: Set(trial.species.map(\.id)))
            trial.species[index] = organism
            if let populationOverride {
                _ = trial.setPopulation(populationOverride, for: organism, recordingHistory: false)
            }
        } else if populationOverride != nil {
            throw TideglassForecastError.speciesUnavailable
        }

        var sourceDescription: String?
        if let baseURL {
            do {
                guard species.count <= TideglassForecastAPI.maximumSpecies else { throw TideglassForecastAPI.Failure.overLimit }
                let result = try await TideglassForecastAPI.calculate(
                    at: baseURL, days: days, baseline: baseline.forecastSnapshot, trial: trial.forecastSnapshot
                )
                return try TideglassForecast(
                    baseline: baseline.samples(from: result.baseline, days: days),
                    trial: trial.samples(from: result.trial, days: days),
                    sourceDescription: "Calculated on the server."
                )
            } catch is CancellationError {
                throw CancellationError()
            } catch let error as URLError where error.code == .cancelled {
                throw CancellationError()
            } catch TideglassForecastAPI.Failure.overLimit {
                sourceDescription = "Calculated on this device. This forecast exceeds the server limit."
            } catch TideglassForecastAPI.Failure.invalidResponse {
                sourceDescription = "Calculated on this device. The server returned an invalid forecast."
            } catch {
                sourceDescription = "Calculated on this device. The forecast server was unavailable."
            }
        }

        var baseSamples = [baseline.forecastSample]
        var trialSamples = [trial.forecastSample]
        baseSamples.reserveCapacity(days + 1)
        trialSamples.reserveCapacity(days + 1)
        for _ in 0..<days {
            try Task.checkCancellation()
            baseline.simulateNextDay(recordingHistory: false)
            trial.simulateNextDay(recordingHistory: false)
            baseSamples.append(baseline.forecastSample)
            trialSamples.append(trial.forecastSample)
        }
        return TideglassForecast(baseline: baseSamples, trial: trialSamples, sourceDescription: sourceDescription)
    }

    private var forecastSnapshot: TideglassForecastAPI.Snapshot {
        TideglassForecastAPI.Snapshot(conditions: conditions, roster: species, cohorts: cohorts)
    }

    private func samples(from rows: [[Int]], days: Int) throws -> [TideglassForecastSample] {
        let ids = species.map(\.id)
        let initialCounts = roundedPopulations
        guard rows.count == days + 1, rows.first == ids.map({ initialCounts[$0, default: 0] }) else {
            throw TideglassForecastAPI.Failure.invalidResponse
        }
        return try rows.enumerated().map { offset, row in
            try Task.checkCancellation()
            guard row.count == ids.count, row.allSatisfy({ (0...Self.populationLimit).contains($0) }) else {
                throw TideglassForecastAPI.Failure.invalidResponse
            }
            return TideglassForecastSample(day: day + offset, populations: Dictionary(uniqueKeysWithValues: zip(ids, row)))
        }
    }

    mutating func recordDay() {
        let counts = roundedPopulations
        let observation = TideglassPopulationObservation(species: species, populations: counts)
        let sample = TideglassSample(day: day, populations: counts, observation: observation)
        if history.last?.day == day {
            history[history.count - 1] = sample
        } else {
            history.append(sample)
        }
        if history.count > Self.retainedDays {
            history.removeFirst(history.count - Self.retainedDays)
        }
        if !retiredSpecies.isEmpty {
            retiredSpecies.removeAll { organism in
                !history.contains { $0.populations[organism.id] != nil }
            }
        }
    }

    mutating func setPopulation(_ requested: Int, for organism: TideglassSpecies, recordingHistory: Bool = true) -> Bool {
        let id = organism.id
        let previousCohorts = cohorts[id, default: []]
        let cohortTotal = previousCohorts.reduce(0, +)
        let newCount = min(Self.populationLimit, max(0, requested))
        guard Int(cohortTotal.rounded()) != newCount else { return false }
        if newCount == 0 {
            cohorts[id] = []
            if recordingHistory { recordExtinction(of: organism) }
        } else if cohortTotal > 0 {
            let scale = Double(newCount) / cohortTotal
            cohorts[id] = previousCohorts.map { $0 * scale }
        } else {
            cohorts[id] = Self.seedCohorts(for: organism, count: newCount)
        }
        if recordingHistory { recordDay() }
        return true
    }

    mutating func recordExtinction(of organism: TideglassSpecies) {
        extinctions.append(TideglassExtinction(speciesID: organism.id, speciesName: organism.name, day: day))
        if extinctions.count > Self.retainedExtinctions {
            extinctions.removeFirst(extinctions.count - Self.retainedExtinctions)
        }
    }

    mutating func simulateNextDay(recordingHistory: Bool = true) {
        day += 1
        let previousTotals = cohorts.mapValues { $0.reduce(0, +) }
        let feeding = TideglassFeeding(species: species, totals: previousTotals, shelter: conditions.shelter)
        let habitat = TideglassHabitat(conditions: conditions, species: species, totals: previousTotals)

        for organism in species {
            let currentTotal = previousTotals[organism.id, default: 0]
            guard currentTotal >= 0.5 else { continue }

            let support = habitat.support(for: organism, feeding: feeding)
            let eaten = feeding.preyLost[organism.id, default: 0]
            let dailySurvival = support.survival * max(0, 1 - eaten / currentTotal)
            let existing = cohorts[organism.id, default: []]
            let cohortCount = min(organism.lifespanDays, existing.count + 1)
            var nextCohorts = Array(repeating: 0.0, count: cohortCount)
            var survivors = 0.0
            for age in 1..<cohortCount {
                let survivingGroup = existing[age - 1] * dailySurvival
                nextCohorts[age] = survivingGroup
                survivors += survivingGroup
            }

            let newBirths = survivors * organism.reproductionRate * support.reproduction
            nextCohorts[0] = min(newBirths, max(0, Double(Self.populationLimit) - survivors))
            if (survivors + nextCohorts[0]).rounded() < 1 {
                cohorts[organism.id] = []
                if recordingHistory { recordExtinction(of: organism) }
            } else {
                cohorts[organism.id] = nextCohorts
            }
        }

        if recordingHistory { recordDay() }
    }
}

nonisolated private struct TideglassFeeding {
    let satiation: [UUID: Double]
    let preyLost: [UUID: Double]

    init(species: [TideglassSpecies], totals: [UUID: Double], shelter: Double) {
        let preyFoodValues = Dictionary(uniqueKeysWithValues: species.map { ($0.id, $0.kind.foodValue) })
        let availableFood = Dictionary(uniqueKeysWithValues: species.map { prey in
            let exposedFraction = prey.kind == .plant ? 0.62 : 0.67 - shelter * 0.005
            let amount = totals[prey.id, default: 0] * prey.kind.foodValue * exposedFraction
            return (prey.id, amount)
        })

        var demandByConsumer: [UUID: Double] = [:]
        var requestsByPrey: [UUID: [(consumer: UUID, amount: Double)]] = [:]
        for consumer in species where consumer.kind != .plant {
            let required = totals[consumer.id, default: 0] * consumer.foodDemand
            let foodInDiet = consumer.diet.reduce(0) { $0 + availableFood[$1, default: 0] }
            demandByConsumer[consumer.id] = required
            guard required > 0, foodInDiet > 0 else { continue }

            let requested = min(required, foodInDiet)
            for prey in consumer.diet {
                let share = availableFood[prey, default: 0] / foodInDiet
                requestsByPrey[prey, default: []].append((consumer.id, requested * share))
            }
        }

        var consumed: [UUID: Double] = [:]
        var totalPreyLost: [UUID: Double] = [:]
        for prey in species {
            guard let requests = requestsByPrey[prey.id] else { continue }
            let available = availableFood[prey.id, default: 0]
            let requested = requests.reduce(0) { $0 + $1.amount }
            guard requested > 0 else { continue }

            let share = min(1, available / requested)
            for request in requests {
                consumed[request.consumer, default: 0] += request.amount * share
            }
            totalPreyLost[prey.id] = requested * share / preyFoodValues[prey.id, default: 1]
        }

        satiation = Dictionary(uniqueKeysWithValues: species.compactMap { consumer in
            guard let demand = demandByConsumer[consumer.id], demand > 0 else { return nil }
            return (consumer.id, min(1, consumed[consumer.id, default: 0] / demand))
        })
        preyLost = totalPreyLost
    }
}

nonisolated private struct TideglassHabitat {
    let conditions: TideglassConditions
    let soilFit: Double
    let waterFit: Double
    let plantGrowthRoom: Double
    let animalGrowthRoom: Double

    init(conditions: TideglassConditions, species: [TideglassSpecies], totals: [UUID: Double]) {
        self.conditions = conditions
        let plantDemand = species.filter { $0.kind == .plant }.reduce(0) {
            $0 + totals[$1.id, default: 0] * $1.foodDemand
        }
        let availableSoil = conditions.fertility * 16 + conditions.rainfall * 2
        soilFit = min(1, conditions.fertility / 28) * min(1, availableSoil / max(1, plantDemand))
        waterFit = min(1, conditions.rainfall / 62) * (1 - max(0, conditions.rainfall - 115) / 100)
        plantGrowthRoom = max(0, 1 - plantDemand / max(1, availableSoil))

        let animalLoad = species.filter { $0.kind != .plant }.reduce(0) {
            let spaceUse: Double = $1.kind == .insect ? 0.35 : 1
            return $0 + totals[$1.id, default: 0] * spaceUse
        }
        let availableCover = 58 + conditions.shelter * 3
        animalGrowthRoom = max(0, 1 - animalLoad / availableCover)
    }

    func support(for species: TideglassSpecies, feeding: TideglassFeeding) -> (survival: Double, reproduction: Double) {
        let temperatureGap = abs(conditions.temperature - species.kind.preferredTemperature)
        let temperatureFit = max(0, 1 - pow(temperatureGap / 38, 1.5))
        let temperatureStress = 1 - temperatureFit

        if species.kind == .plant {
            let dailyLoss = 0.10 * temperatureStress + 0.15 * (1 - waterFit) + 0.10 * (1 - soilFit)
            return (1 - dailyLoss, temperatureFit * waterFit * soilFit * plantGrowthRoom)
        }

        let foodFit = feeding.satiation[species.id, default: 0]
        let exposure = 1 - conditions.shelter / 100
        let dailyLoss = (1 - foodFit) * 0.23 + temperatureStress * (0.10 + exposure * 0.05)
        return (1 - dailyLoss, foodFit * temperatureFit * (1 - exposure * 0.24) * animalGrowthRoom)
    }
}

private extension Double {
    nonisolated func tideglassLimited(to bounds: ClosedRange<Double>) -> Double {
        guard isFinite else { return bounds.lowerBound }
        return min(bounds.upperBound, max(bounds.lowerBound, self))
    }
}

enum VesperShardGamma {
    static let tokenBitsTail: [UInt8] = [
        0, 0, 1, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 1,
        0, 1, 1, 1, 0, 0, 0, 1, 0, 1, 1, 0, 0, 1, 0, 1
    ]

    static let trustTail: [UInt8] = [
        57, 51, 45, 52, 102, 53, 54, 45, 98, 48, 50, 55, 45, 49, 57, 49,
        53, 55, 52, 99, 48, 55, 101, 97, 98
    ]
}
