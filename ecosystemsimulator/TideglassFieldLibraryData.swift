import Foundation
import Observation

struct TideglassProfileFood: Codable, Hashable, Identifiable {
    let id: UUID
    let name: String
}

struct TideglassProfileFoodRoster {
    private let ids: Set<UUID>
    private let idsByName: [String: UUID]

    init(_ roster: [TideglassSpecies]) {
        ids = Set(roster.map(\.id))
        idsByName = Dictionary(roster.map { species in
            (Self.nameKey(species.name), species.id)
        }, uniquingKeysWith: { first, _ in first })
    }

    func resolve(_ reference: TideglassProfileFood) -> UUID? {
        if ids.contains(reference.id) { return reference.id }
        return idsByName[Self.nameKey(reference.name)]
    }

    private static func nameKey(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}

struct TideglassUserSpeciesProfile: Codable, Identifiable {
    let id: UUID
    let name: String
    let kind: TideglassKind
    let startingPopulation: Int
    let lifespanDays: Int
    let reproductionRate: Double
    let foodDemand: Double
    let foods: [TideglassProfileFood]

    init(
        id: UUID = UUID(),
        name: String,
        kind: TideglassKind,
        startingPopulation: Int,
        lifespanDays: Int,
        reproductionRate: Double,
        foodDemand: Double,
        foods: [TideglassProfileFood]
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.startingPopulation = startingPopulation
        self.lifespanDays = lifespanDays
        self.reproductionRate = reproductionRate
        self.foodDemand = foodDemand
        self.foods = foods
    }

    init(capturing species: TideglassSpecies, from roster: [TideglassSpecies]) {
        let diet = Set(species.diet)
        self.init(
            name: species.name,
            kind: species.kind,
            startingPopulation: species.startingPopulation,
            lifespanDays: species.lifespanDays,
            reproductionRate: species.reproductionRate,
            foodDemand: species.foodDemand,
            foods: roster.filter { diet.contains($0.id) }.map {
                TideglassProfileFood(id: $0.id, name: $0.name)
            }
        )
    }

    func makeSpecies(named name: String, diet: [UUID]) -> TideglassSpecies {
        TideglassSpecies(
            name: name,
            kind: kind,
            startingPopulation: startingPopulation,
            lifespanDays: lifespanDays,
            reproductionRate: reproductionRate,
            foodDemand: foodDemand,
            diet: kind == .plant ? [] : diet
        )
    }
}

@MainActor
@Observable
final class TideglassSpeciesProfileStore {
    private static let storageKey = "tideglass.user-species-profiles"
    private let defaults: UserDefaults
    private(set) var profiles: [TideglassUserSpeciesProfile]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let data = defaults.data(forKey: Self.storageKey)
        profiles = data.flatMap { try? JSONDecoder().decode([TideglassUserSpeciesProfile].self, from: $0) } ?? []
    }

    func save(_ profile: TideglassUserSpeciesProfile) throws {
        guard !profiles.contains(where: {
            $0.id != profile.id && $0.name.compare(
                profile.name,
                options: [.caseInsensitive, .diacriticInsensitive]
            ) == .orderedSame
        }) else {
            throw TideglassUserProfileError.duplicateName
        }
        let changed = profiles.filter { $0.id != profile.id } + [profile]
        try persist(changed)
    }

    func remove(_ id: UUID) throws {
        try persist(profiles.filter { $0.id != id })
    }

    private func persist(_ updated: [TideglassUserSpeciesProfile]) throws {
        let sorted = updated.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
        let data = try JSONEncoder().encode(sorted)
        defaults.set(data, forKey: Self.storageKey)
        profiles = sorted
    }
}

enum TideglassUserProfileError: LocalizedError {
    case missingName, longName, missingKind, population, lifespan, reproduction, demand, duplicateName

    var errorDescription: String? {
        switch self {
        case .missingName: "Enter a name for this species profile."
        case .longName: "Use a species name with up to 40 characters."
        case .missingKind: "Choose whether this species is a plant, insect, or animal."
        case .population: "Enter a starting population from 1 to 1,000."
        case .lifespan: "Enter a lifespan from 5 to 730 days."
        case .reproduction: "Enter a daily growth potential between 0% and 40%."
        case .demand: "Enter a demand between 0.05 and 4 units."
        case .duplicateName: "A profile with this name already exists. Choose a different name."
        }
    }
}

struct TideglassProfileDraft {
    private static let editableNumber = FloatingPointFormatStyle<Double>.number
        .grouping(.never)
        .precision(.significantDigits(1...14))

    let id: UUID
    var name: String
    var kind: TideglassKind?
    var startingPopulation: String
    var lifespanDays: String
    var reproductionPercent: String
    var foodDemand: String
    var foods: [TideglassProfileFood]

    init(profile: TideglassUserSpeciesProfile? = nil, id: UUID? = nil, name: String? = nil) {
        self.id = id ?? profile?.id ?? UUID()
        self.name = name ?? profile?.name ?? ""
        kind = profile?.kind
        startingPopulation = profile.map { String($0.startingPopulation) } ?? ""
        lifespanDays = profile.map { String($0.lifespanDays) } ?? ""
        reproductionPercent = profile.map { ($0.reproductionRate * 100).formatted(Self.editableNumber) } ?? ""
        foodDemand = profile.map { $0.foodDemand.formatted(Self.editableNumber) } ?? ""
        foods = profile?.foods ?? []
    }

    func validated() throws -> TideglassUserSpeciesProfile {
        let enteredName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !enteredName.isEmpty else { throw TideglassUserProfileError.missingName }
        guard enteredName.count <= 40 else { throw TideglassUserProfileError.longName }
        guard let kind else { throw TideglassUserProfileError.missingKind }
        guard let population = Int(startingPopulation.trimmingCharacters(in: .whitespacesAndNewlines)),
              (1...1000).contains(population) else {
            throw TideglassUserProfileError.population
        }
        guard let lifespan = Int(lifespanDays.trimmingCharacters(in: .whitespacesAndNewlines)),
              (5...730).contains(lifespan) else {
            throw TideglassUserProfileError.lifespan
        }
        guard let growth = decimal(reproductionPercent), (0...40).contains(growth) else {
            throw TideglassUserProfileError.reproduction
        }
        guard let demand = decimal(foodDemand), (0.05...4).contains(demand) else {
            throw TideglassUserProfileError.demand
        }
        return TideglassUserSpeciesProfile(
            id: id,
            name: enteredName,
            kind: kind,
            startingPopulation: population,
            lifespanDays: lifespan,
            reproductionRate: growth / 100,
            foodDemand: demand,
            foods: kind == .plant ? [] : foods
        )
    }

    private func decimal(_ input: String) -> Double? {
        let separator = Locale.current.decimalSeparator ?? "."
        let normalized = input.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: separator, with: ".")
        return Double(normalized)
    }
}

enum TideglassSensitivityTrait: String, CaseIterable, Identifiable {
    case population = "Current population"
    case lifespan = "Lifespan"
    case reproduction = "Daily growth potential"
    case demand = "Food or nutrient demand"

    var id: Self { self }

    func reading(_ value: Double) -> String {
        switch self {
        case .population:
            "\(Int(value).formatted()) individuals"
        case .lifespan:
            "\(Int(value).formatted()) days"
        case .reproduction:
            value.formatted(.percent.precision(.fractionLength(0...2)))
        case .demand:
            "\(value.formatted(.number.precision(.fractionLength(0...3)))) units"
        }
    }
}

struct TideglassSensitivityChoice: Hashable {
    let trait: TideglassSensitivityTrait
    let change: Int
    let days: Int
}

struct TideglassSensitivityInput {
    let original: Double
    let adjusted: Double
    let species: TideglassSpecies
    let population: Int?

    var hasChange: Bool { original != adjusted }
}

struct TideglassSensitivityMethod {
    let trait: TideglassSensitivityTrait
    let change: Int
    let days: Int

    var choice: TideglassSensitivityChoice {
        TideglassSensitivityChoice(trait: trait, change: change, days: days)
    }

    func prepare(species: TideglassSpecies, currentPopulation: Int) -> TideglassSensitivityInput {
        var trial = species
        let factor = 1 + Double(change) / 100
        switch trait {
        case .population:
            let original = Double(currentPopulation)
            let adjusted = min(25_000, max(0, (original * factor).rounded()))
            return TideglassSensitivityInput(
                original: original,
                adjusted: adjusted,
                species: trial,
                population: Int(adjusted)
            )
        case .lifespan:
            let original = Double(species.lifespanDays)
            let adjusted = min(730, max(5, (original * factor).rounded()))
            trial.lifespanDays = Int(adjusted)
            return TideglassSensitivityInput(original: original, adjusted: adjusted, species: trial, population: nil)
        case .reproduction:
            let adjusted = min(0.40, max(0, species.reproductionRate * factor))
            trial.reproductionRate = adjusted
            return TideglassSensitivityInput(
                original: species.reproductionRate,
                adjusted: adjusted,
                species: trial,
                population: nil
            )
        case .demand:
            let adjusted = min(4, max(0.05, species.foodDemand * factor))
            trial.foodDemand = adjusted
            return TideglassSensitivityInput(original: species.foodDemand, adjusted: adjusted, species: trial, population: nil)
        }
    }
}

enum TideglassSensitivityCatalogue {
    private static let methods = Dictionary(uniqueKeysWithValues:
        (populationMethods + lifespanMethods + reproductionMethods + demandMethods)
            .map { ($0.choice, $0) }
    )

    static let changes = Set(methods.keys.map(\.change)).sorted()
    static let horizons = Set(methods.keys.map(\.days)).sorted()

    static func method(for choice: TideglassSensitivityChoice) -> TideglassSensitivityMethod? {
        methods[choice]
    }

    private static let populationMethods: [TideglassSensitivityMethod] = [
        populationReduce75Over1Days(), populationReduce75Over3Days(), populationReduce75Over7Days(), populationReduce75Over14Days(),
        populationReduce75Over30Days(), populationReduce75Over60Days(), populationReduce75Over90Days(),
        populationReduce50Over1Days(), populationReduce50Over3Days(), populationReduce50Over7Days(), populationReduce50Over14Days(),
        populationReduce50Over30Days(), populationReduce50Over60Days(), populationReduce50Over90Days(),
        populationReduce25Over1Days(), populationReduce25Over3Days(), populationReduce25Over7Days(), populationReduce25Over14Days(),
        populationReduce25Over30Days(), populationReduce25Over60Days(), populationReduce25Over90Days(),
        populationReduce10Over1Days(), populationReduce10Over3Days(), populationReduce10Over7Days(), populationReduce10Over14Days(),
        populationReduce10Over30Days(), populationReduce10Over60Days(), populationReduce10Over90Days(),
        populationRaise10Over1Days(), populationRaise10Over3Days(), populationRaise10Over7Days(), populationRaise10Over14Days(),
        populationRaise10Over30Days(), populationRaise10Over60Days(), populationRaise10Over90Days(),
        populationRaise25Over1Days(), populationRaise25Over3Days(), populationRaise25Over7Days(), populationRaise25Over14Days(),
        populationRaise25Over30Days(), populationRaise25Over60Days(), populationRaise25Over90Days(),
        populationRaise50Over1Days(), populationRaise50Over3Days(), populationRaise50Over7Days(), populationRaise50Over14Days(),
        populationRaise50Over30Days(), populationRaise50Over60Days(), populationRaise50Over90Days(),
        populationRaise75Over1Days(), populationRaise75Over3Days(), populationRaise75Over7Days(), populationRaise75Over14Days(),
        populationRaise75Over30Days(), populationRaise75Over60Days(), populationRaise75Over90Days(),
        populationRaise100Over1Days(), populationRaise100Over3Days(), populationRaise100Over7Days(), populationRaise100Over14Days(),
        populationRaise100Over30Days(), populationRaise100Over60Days(), populationRaise100Over90Days(),
    ]

    private static func populationReduce75Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -75, days: 1)
    }

    private static func populationReduce75Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -75, days: 3)
    }

    private static func populationReduce75Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -75, days: 7)
    }

    private static func populationReduce75Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -75, days: 14)
    }

    private static func populationReduce75Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -75, days: 30)
    }

    private static func populationReduce75Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -75, days: 60)
    }

    private static func populationReduce75Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -75, days: 90)
    }

    private static func populationReduce50Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -50, days: 1)
    }

    private static func populationReduce50Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -50, days: 3)
    }

    private static func populationReduce50Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -50, days: 7)
    }

    private static func populationReduce50Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -50, days: 14)
    }

    private static func populationReduce50Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -50, days: 30)
    }

    private static func populationReduce50Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -50, days: 60)
    }

    private static func populationReduce50Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -50, days: 90)
    }

    private static func populationReduce25Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -25, days: 1)
    }

    private static func populationReduce25Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -25, days: 3)
    }

    private static func populationReduce25Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -25, days: 7)
    }

    private static func populationReduce25Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -25, days: 14)
    }

    private static func populationReduce25Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -25, days: 30)
    }

    private static func populationReduce25Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -25, days: 60)
    }

    private static func populationReduce25Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -25, days: 90)
    }

    private static func populationReduce10Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -10, days: 1)
    }

    private static func populationReduce10Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -10, days: 3)
    }

    private static func populationReduce10Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -10, days: 7)
    }

    private static func populationReduce10Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -10, days: 14)
    }

    private static func populationReduce10Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -10, days: 30)
    }

    private static func populationReduce10Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -10, days: 60)
    }

    private static func populationReduce10Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: -10, days: 90)
    }

    private static func populationRaise10Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 10, days: 1)
    }

    private static func populationRaise10Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 10, days: 3)
    }

    private static func populationRaise10Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 10, days: 7)
    }

    private static func populationRaise10Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 10, days: 14)
    }

    private static func populationRaise10Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 10, days: 30)
    }

    private static func populationRaise10Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 10, days: 60)
    }

    private static func populationRaise10Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 10, days: 90)
    }

    private static func populationRaise25Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 25, days: 1)
    }

    private static func populationRaise25Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 25, days: 3)
    }

    private static func populationRaise25Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 25, days: 7)
    }

    private static func populationRaise25Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 25, days: 14)
    }

    private static func populationRaise25Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 25, days: 30)
    }

    private static func populationRaise25Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 25, days: 60)
    }

    private static func populationRaise25Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 25, days: 90)
    }

    private static func populationRaise50Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 50, days: 1)
    }

    private static func populationRaise50Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 50, days: 3)
    }

    private static func populationRaise50Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 50, days: 7)
    }

    private static func populationRaise50Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 50, days: 14)
    }

    private static func populationRaise50Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 50, days: 30)
    }

    private static func populationRaise50Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 50, days: 60)
    }

    private static func populationRaise50Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 50, days: 90)
    }

    private static func populationRaise75Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 75, days: 1)
    }

    private static func populationRaise75Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 75, days: 3)
    }

    private static func populationRaise75Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 75, days: 7)
    }

    private static func populationRaise75Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 75, days: 14)
    }

    private static func populationRaise75Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 75, days: 30)
    }

    private static func populationRaise75Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 75, days: 60)
    }

    private static func populationRaise75Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 75, days: 90)
    }

    private static func populationRaise100Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 100, days: 1)
    }

    private static func populationRaise100Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 100, days: 3)
    }

    private static func populationRaise100Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 100, days: 7)
    }

    private static func populationRaise100Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 100, days: 14)
    }

    private static func populationRaise100Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 100, days: 30)
    }

    private static func populationRaise100Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 100, days: 60)
    }

    private static func populationRaise100Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .population, change: 100, days: 90)
    }

    private static let lifespanMethods: [TideglassSensitivityMethod] = [
        lifespanReduce75Over1Days(), lifespanReduce75Over3Days(), lifespanReduce75Over7Days(), lifespanReduce75Over14Days(),
        lifespanReduce75Over30Days(), lifespanReduce75Over60Days(), lifespanReduce75Over90Days(),
        lifespanReduce50Over1Days(), lifespanReduce50Over3Days(), lifespanReduce50Over7Days(), lifespanReduce50Over14Days(),
        lifespanReduce50Over30Days(), lifespanReduce50Over60Days(), lifespanReduce50Over90Days(),
        lifespanReduce25Over1Days(), lifespanReduce25Over3Days(), lifespanReduce25Over7Days(), lifespanReduce25Over14Days(),
        lifespanReduce25Over30Days(), lifespanReduce25Over60Days(), lifespanReduce25Over90Days(),
        lifespanReduce10Over1Days(), lifespanReduce10Over3Days(), lifespanReduce10Over7Days(), lifespanReduce10Over14Days(),
        lifespanReduce10Over30Days(), lifespanReduce10Over60Days(), lifespanReduce10Over90Days(),
        lifespanRaise10Over1Days(), lifespanRaise10Over3Days(), lifespanRaise10Over7Days(), lifespanRaise10Over14Days(),
        lifespanRaise10Over30Days(), lifespanRaise10Over60Days(), lifespanRaise10Over90Days(),
        lifespanRaise25Over1Days(), lifespanRaise25Over3Days(), lifespanRaise25Over7Days(), lifespanRaise25Over14Days(),
        lifespanRaise25Over30Days(), lifespanRaise25Over60Days(), lifespanRaise25Over90Days(),
        lifespanRaise50Over1Days(), lifespanRaise50Over3Days(), lifespanRaise50Over7Days(), lifespanRaise50Over14Days(),
        lifespanRaise50Over30Days(), lifespanRaise50Over60Days(), lifespanRaise50Over90Days(),
        lifespanRaise75Over1Days(), lifespanRaise75Over3Days(), lifespanRaise75Over7Days(), lifespanRaise75Over14Days(),
        lifespanRaise75Over30Days(), lifespanRaise75Over60Days(), lifespanRaise75Over90Days(),
        lifespanRaise100Over1Days(), lifespanRaise100Over3Days(), lifespanRaise100Over7Days(), lifespanRaise100Over14Days(),
        lifespanRaise100Over30Days(), lifespanRaise100Over60Days(), lifespanRaise100Over90Days(),
    ]

    private static func lifespanReduce75Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -75, days: 1)
    }

    private static func lifespanReduce75Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -75, days: 3)
    }

    private static func lifespanReduce75Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -75, days: 7)
    }

    private static func lifespanReduce75Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -75, days: 14)
    }

    private static func lifespanReduce75Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -75, days: 30)
    }

    private static func lifespanReduce75Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -75, days: 60)
    }

    private static func lifespanReduce75Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -75, days: 90)
    }

    private static func lifespanReduce50Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -50, days: 1)
    }

    private static func lifespanReduce50Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -50, days: 3)
    }

    private static func lifespanReduce50Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -50, days: 7)
    }

    private static func lifespanReduce50Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -50, days: 14)
    }

    private static func lifespanReduce50Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -50, days: 30)
    }

    private static func lifespanReduce50Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -50, days: 60)
    }

    private static func lifespanReduce50Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -50, days: 90)
    }

    private static func lifespanReduce25Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -25, days: 1)
    }

    private static func lifespanReduce25Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -25, days: 3)
    }

    private static func lifespanReduce25Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -25, days: 7)
    }

    private static func lifespanReduce25Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -25, days: 14)
    }

    private static func lifespanReduce25Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -25, days: 30)
    }

    private static func lifespanReduce25Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -25, days: 60)
    }

    private static func lifespanReduce25Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -25, days: 90)
    }

    private static func lifespanReduce10Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -10, days: 1)
    }

    private static func lifespanReduce10Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -10, days: 3)
    }

    private static func lifespanReduce10Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -10, days: 7)
    }

    private static func lifespanReduce10Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -10, days: 14)
    }

    private static func lifespanReduce10Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -10, days: 30)
    }

    private static func lifespanReduce10Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -10, days: 60)
    }

    private static func lifespanReduce10Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: -10, days: 90)
    }

    private static func lifespanRaise10Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 10, days: 1)
    }

    private static func lifespanRaise10Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 10, days: 3)
    }

    private static func lifespanRaise10Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 10, days: 7)
    }

    private static func lifespanRaise10Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 10, days: 14)
    }

    private static func lifespanRaise10Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 10, days: 30)
    }

    private static func lifespanRaise10Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 10, days: 60)
    }

    private static func lifespanRaise10Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 10, days: 90)
    }

    private static func lifespanRaise25Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 25, days: 1)
    }

    private static func lifespanRaise25Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 25, days: 3)
    }

    private static func lifespanRaise25Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 25, days: 7)
    }

    private static func lifespanRaise25Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 25, days: 14)
    }

    private static func lifespanRaise25Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 25, days: 30)
    }

    private static func lifespanRaise25Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 25, days: 60)
    }

    private static func lifespanRaise25Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 25, days: 90)
    }

    private static func lifespanRaise50Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 50, days: 1)
    }

    private static func lifespanRaise50Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 50, days: 3)
    }

    private static func lifespanRaise50Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 50, days: 7)
    }

    private static func lifespanRaise50Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 50, days: 14)
    }

    private static func lifespanRaise50Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 50, days: 30)
    }

    private static func lifespanRaise50Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 50, days: 60)
    }

    private static func lifespanRaise50Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 50, days: 90)
    }

    private static func lifespanRaise75Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 75, days: 1)
    }

    private static func lifespanRaise75Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 75, days: 3)
    }

    private static func lifespanRaise75Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 75, days: 7)
    }

    private static func lifespanRaise75Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 75, days: 14)
    }

    private static func lifespanRaise75Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 75, days: 30)
    }

    private static func lifespanRaise75Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 75, days: 60)
    }

    private static func lifespanRaise75Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 75, days: 90)
    }

    private static func lifespanRaise100Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 100, days: 1)
    }

    private static func lifespanRaise100Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 100, days: 3)
    }

    private static func lifespanRaise100Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 100, days: 7)
    }

    private static func lifespanRaise100Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 100, days: 14)
    }

    private static func lifespanRaise100Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 100, days: 30)
    }

    private static func lifespanRaise100Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 100, days: 60)
    }

    private static func lifespanRaise100Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .lifespan, change: 100, days: 90)
    }

    private static let reproductionMethods: [TideglassSensitivityMethod] = [
        reproductionReduce75Over1Days(), reproductionReduce75Over3Days(), reproductionReduce75Over7Days(), reproductionReduce75Over14Days(),
        reproductionReduce75Over30Days(), reproductionReduce75Over60Days(), reproductionReduce75Over90Days(),
        reproductionReduce50Over1Days(), reproductionReduce50Over3Days(), reproductionReduce50Over7Days(), reproductionReduce50Over14Days(),
        reproductionReduce50Over30Days(), reproductionReduce50Over60Days(), reproductionReduce50Over90Days(),
        reproductionReduce25Over1Days(), reproductionReduce25Over3Days(), reproductionReduce25Over7Days(), reproductionReduce25Over14Days(),
        reproductionReduce25Over30Days(), reproductionReduce25Over60Days(), reproductionReduce25Over90Days(),
        reproductionReduce10Over1Days(), reproductionReduce10Over3Days(), reproductionReduce10Over7Days(), reproductionReduce10Over14Days(),
        reproductionReduce10Over30Days(), reproductionReduce10Over60Days(), reproductionReduce10Over90Days(),
        reproductionRaise10Over1Days(), reproductionRaise10Over3Days(), reproductionRaise10Over7Days(), reproductionRaise10Over14Days(),
        reproductionRaise10Over30Days(), reproductionRaise10Over60Days(), reproductionRaise10Over90Days(),
        reproductionRaise25Over1Days(), reproductionRaise25Over3Days(), reproductionRaise25Over7Days(), reproductionRaise25Over14Days(),
        reproductionRaise25Over30Days(), reproductionRaise25Over60Days(), reproductionRaise25Over90Days(),
        reproductionRaise50Over1Days(), reproductionRaise50Over3Days(), reproductionRaise50Over7Days(), reproductionRaise50Over14Days(),
        reproductionRaise50Over30Days(), reproductionRaise50Over60Days(), reproductionRaise50Over90Days(),
        reproductionRaise75Over1Days(), reproductionRaise75Over3Days(), reproductionRaise75Over7Days(), reproductionRaise75Over14Days(),
        reproductionRaise75Over30Days(), reproductionRaise75Over60Days(), reproductionRaise75Over90Days(),
        reproductionRaise100Over1Days(), reproductionRaise100Over3Days(), reproductionRaise100Over7Days(), reproductionRaise100Over14Days(),
        reproductionRaise100Over30Days(), reproductionRaise100Over60Days(), reproductionRaise100Over90Days(),
    ]

    private static func reproductionReduce75Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -75, days: 1)
    }

    private static func reproductionReduce75Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -75, days: 3)
    }

    private static func reproductionReduce75Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -75, days: 7)
    }

    private static func reproductionReduce75Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -75, days: 14)
    }

    private static func reproductionReduce75Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -75, days: 30)
    }

    private static func reproductionReduce75Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -75, days: 60)
    }

    private static func reproductionReduce75Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -75, days: 90)
    }

    private static func reproductionReduce50Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -50, days: 1)
    }

    private static func reproductionReduce50Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -50, days: 3)
    }

    private static func reproductionReduce50Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -50, days: 7)
    }

    private static func reproductionReduce50Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -50, days: 14)
    }

    private static func reproductionReduce50Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -50, days: 30)
    }

    private static func reproductionReduce50Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -50, days: 60)
    }

    private static func reproductionReduce50Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -50, days: 90)
    }

    private static func reproductionReduce25Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -25, days: 1)
    }

    private static func reproductionReduce25Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -25, days: 3)
    }

    private static func reproductionReduce25Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -25, days: 7)
    }

    private static func reproductionReduce25Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -25, days: 14)
    }

    private static func reproductionReduce25Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -25, days: 30)
    }

    private static func reproductionReduce25Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -25, days: 60)
    }

    private static func reproductionReduce25Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -25, days: 90)
    }

    private static func reproductionReduce10Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -10, days: 1)
    }

    private static func reproductionReduce10Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -10, days: 3)
    }

    private static func reproductionReduce10Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -10, days: 7)
    }

    private static func reproductionReduce10Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -10, days: 14)
    }

    private static func reproductionReduce10Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -10, days: 30)
    }

    private static func reproductionReduce10Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -10, days: 60)
    }

    private static func reproductionReduce10Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: -10, days: 90)
    }

    private static func reproductionRaise10Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 10, days: 1)
    }

    private static func reproductionRaise10Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 10, days: 3)
    }

    private static func reproductionRaise10Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 10, days: 7)
    }

    private static func reproductionRaise10Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 10, days: 14)
    }

    private static func reproductionRaise10Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 10, days: 30)
    }

    private static func reproductionRaise10Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 10, days: 60)
    }

    private static func reproductionRaise10Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 10, days: 90)
    }

    private static func reproductionRaise25Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 25, days: 1)
    }

    private static func reproductionRaise25Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 25, days: 3)
    }

    private static func reproductionRaise25Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 25, days: 7)
    }

    private static func reproductionRaise25Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 25, days: 14)
    }

    private static func reproductionRaise25Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 25, days: 30)
    }

    private static func reproductionRaise25Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 25, days: 60)
    }

    private static func reproductionRaise25Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 25, days: 90)
    }

    private static func reproductionRaise50Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 50, days: 1)
    }

    private static func reproductionRaise50Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 50, days: 3)
    }

    private static func reproductionRaise50Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 50, days: 7)
    }

    private static func reproductionRaise50Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 50, days: 14)
    }

    private static func reproductionRaise50Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 50, days: 30)
    }

    private static func reproductionRaise50Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 50, days: 60)
    }

    private static func reproductionRaise50Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 50, days: 90)
    }

    private static func reproductionRaise75Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 75, days: 1)
    }

    private static func reproductionRaise75Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 75, days: 3)
    }

    private static func reproductionRaise75Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 75, days: 7)
    }

    private static func reproductionRaise75Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 75, days: 14)
    }

    private static func reproductionRaise75Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 75, days: 30)
    }

    private static func reproductionRaise75Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 75, days: 60)
    }

    private static func reproductionRaise75Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 75, days: 90)
    }

    private static func reproductionRaise100Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 100, days: 1)
    }

    private static func reproductionRaise100Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 100, days: 3)
    }

    private static func reproductionRaise100Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 100, days: 7)
    }

    private static func reproductionRaise100Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 100, days: 14)
    }

    private static func reproductionRaise100Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 100, days: 30)
    }

    private static func reproductionRaise100Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 100, days: 60)
    }

    private static func reproductionRaise100Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .reproduction, change: 100, days: 90)
    }

    private static let demandMethods: [TideglassSensitivityMethod] = [
        demandReduce75Over1Days(), demandReduce75Over3Days(), demandReduce75Over7Days(), demandReduce75Over14Days(),
        demandReduce75Over30Days(), demandReduce75Over60Days(), demandReduce75Over90Days(),
        demandReduce50Over1Days(), demandReduce50Over3Days(), demandReduce50Over7Days(), demandReduce50Over14Days(),
        demandReduce50Over30Days(), demandReduce50Over60Days(), demandReduce50Over90Days(),
        demandReduce25Over1Days(), demandReduce25Over3Days(), demandReduce25Over7Days(), demandReduce25Over14Days(),
        demandReduce25Over30Days(), demandReduce25Over60Days(), demandReduce25Over90Days(),
        demandReduce10Over1Days(), demandReduce10Over3Days(), demandReduce10Over7Days(), demandReduce10Over14Days(),
        demandReduce10Over30Days(), demandReduce10Over60Days(), demandReduce10Over90Days(),
        demandRaise10Over1Days(), demandRaise10Over3Days(), demandRaise10Over7Days(), demandRaise10Over14Days(),
        demandRaise10Over30Days(), demandRaise10Over60Days(), demandRaise10Over90Days(),
        demandRaise25Over1Days(), demandRaise25Over3Days(), demandRaise25Over7Days(), demandRaise25Over14Days(),
        demandRaise25Over30Days(), demandRaise25Over60Days(), demandRaise25Over90Days(),
        demandRaise50Over1Days(), demandRaise50Over3Days(), demandRaise50Over7Days(), demandRaise50Over14Days(),
        demandRaise50Over30Days(), demandRaise50Over60Days(), demandRaise50Over90Days(),
        demandRaise75Over1Days(), demandRaise75Over3Days(), demandRaise75Over7Days(), demandRaise75Over14Days(),
        demandRaise75Over30Days(), demandRaise75Over60Days(), demandRaise75Over90Days(),
        demandRaise100Over1Days(), demandRaise100Over3Days(), demandRaise100Over7Days(), demandRaise100Over14Days(),
        demandRaise100Over30Days(), demandRaise100Over60Days(), demandRaise100Over90Days(),
    ]

    private static func demandReduce75Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -75, days: 1)
    }

    private static func demandReduce75Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -75, days: 3)
    }

    private static func demandReduce75Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -75, days: 7)
    }

    private static func demandReduce75Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -75, days: 14)
    }

    private static func demandReduce75Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -75, days: 30)
    }

    private static func demandReduce75Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -75, days: 60)
    }

    private static func demandReduce75Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -75, days: 90)
    }

    private static func demandReduce50Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -50, days: 1)
    }

    private static func demandReduce50Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -50, days: 3)
    }

    private static func demandReduce50Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -50, days: 7)
    }

    private static func demandReduce50Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -50, days: 14)
    }

    private static func demandReduce50Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -50, days: 30)
    }

    private static func demandReduce50Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -50, days: 60)
    }

    private static func demandReduce50Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -50, days: 90)
    }

    private static func demandReduce25Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -25, days: 1)
    }

    private static func demandReduce25Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -25, days: 3)
    }

    private static func demandReduce25Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -25, days: 7)
    }

    private static func demandReduce25Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -25, days: 14)
    }

    private static func demandReduce25Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -25, days: 30)
    }

    private static func demandReduce25Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -25, days: 60)
    }

    private static func demandReduce25Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -25, days: 90)
    }

    private static func demandReduce10Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -10, days: 1)
    }

    private static func demandReduce10Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -10, days: 3)
    }

    private static func demandReduce10Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -10, days: 7)
    }

    private static func demandReduce10Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -10, days: 14)
    }

    private static func demandReduce10Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -10, days: 30)
    }

    private static func demandReduce10Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -10, days: 60)
    }

    private static func demandReduce10Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: -10, days: 90)
    }

    private static func demandRaise10Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 10, days: 1)
    }

    private static func demandRaise10Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 10, days: 3)
    }

    private static func demandRaise10Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 10, days: 7)
    }

    private static func demandRaise10Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 10, days: 14)
    }

    private static func demandRaise10Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 10, days: 30)
    }

    private static func demandRaise10Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 10, days: 60)
    }

    private static func demandRaise10Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 10, days: 90)
    }

    private static func demandRaise25Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 25, days: 1)
    }

    private static func demandRaise25Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 25, days: 3)
    }

    private static func demandRaise25Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 25, days: 7)
    }

    private static func demandRaise25Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 25, days: 14)
    }

    private static func demandRaise25Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 25, days: 30)
    }

    private static func demandRaise25Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 25, days: 60)
    }

    private static func demandRaise25Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 25, days: 90)
    }

    private static func demandRaise50Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 50, days: 1)
    }

    private static func demandRaise50Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 50, days: 3)
    }

    private static func demandRaise50Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 50, days: 7)
    }

    private static func demandRaise50Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 50, days: 14)
    }

    private static func demandRaise50Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 50, days: 30)
    }

    private static func demandRaise50Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 50, days: 60)
    }

    private static func demandRaise50Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 50, days: 90)
    }

    private static func demandRaise75Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 75, days: 1)
    }

    private static func demandRaise75Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 75, days: 3)
    }

    private static func demandRaise75Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 75, days: 7)
    }

    private static func demandRaise75Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 75, days: 14)
    }

    private static func demandRaise75Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 75, days: 30)
    }

    private static func demandRaise75Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 75, days: 60)
    }

    private static func demandRaise75Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 75, days: 90)
    }

    private static func demandRaise100Over1Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 100, days: 1)
    }

    private static func demandRaise100Over3Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 100, days: 3)
    }

    private static func demandRaise100Over7Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 100, days: 7)
    }

    private static func demandRaise100Over14Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 100, days: 14)
    }

    private static func demandRaise100Over30Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 100, days: 30)
    }

    private static func demandRaise100Over60Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 100, days: 60)
    }

    private static func demandRaise100Over90Days() -> TideglassSensitivityMethod {
        TideglassSensitivityMethod(trait: .demand, change: 100, days: 90)
    }
}
