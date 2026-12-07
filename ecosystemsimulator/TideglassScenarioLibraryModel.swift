import Foundation
import Observation

enum TideglassScenarioAxis: String, Codable, CaseIterable, Identifiable {
    case temperature, rainfall, fertility, shelter

    var id: Self { self }

    var title: String {
        switch self {
        case .temperature: "Temperature"
        case .rainfall: "Monthly rainfall"
        case .fertility: "Soil fertility"
        case .shelter: "Shelter"
        }
    }

    var icon: String {
        switch self {
        case .temperature: "thermometer.medium"
        case .rainfall: "drop"
        case .fertility: "leaf"
        case .shelter: "tree"
        }
    }

    var climateField: WritableKeyPath<TideglassConditions, Double> {
        switch self {
        case .temperature: \.temperature
        case .rainfall: \.rainfall
        case .fertility: \.fertility
        case .shelter: \.shelter
        }
    }

    var range: ClosedRange<Double> {
        switch self {
        case .temperature: -10...45
        case .rainfall: 0...150
        case .fertility, .shelter: 0...100
        }
    }

    var increments: [Int] {
        switch self {
        case .temperature: [1, 2, 3, 5, 10]
        case .rainfall, .fertility, .shelter: [5, 10, 15, 25, 40]
        }
    }

    func valueLabel(_ amount: Double) -> String {
        let number = amount.formatted(.number.precision(.fractionLength(0...2)))
        switch self {
        case .temperature: return "\(number) °C"
        case .rainfall: return "\(number) mm"
        case .fertility, .shelter: return "\(number)%"
        }
    }

    func incrementLabel(_ amount: Int) -> String {
        switch self {
        case .temperature, .rainfall: valueLabel(Double(amount))
        case .fertility, .shelter: "\(amount) percentage points"
        }
    }
}

enum TideglassScenarioAdjustment: String, Codable, CaseIterable, Identifiable {
    case relative = "Relative change"
    case exact = "Exact value"

    var id: Self { self }
}

enum TideglassScenarioDirection: String, Codable, CaseIterable, Identifiable {
    case increase = "Increase"
    case decrease = "Decrease"

    var id: Self { self }
    var sign: Int { self == .increase ? 1 : -1 }
}

enum TideglassScenarioError: LocalizedError {
    case missingName
    case duplicateName
    case invalidRelativeChange
    case invalidTarget(String)
    case invalidHorizon
    case noChange
    case setupRequired
    case rosterRequired

    var errorDescription: String? {
        switch self {
        case .missingName: "Enter a name for the plan."
        case .duplicateName: "A plan with this name already exists."
        case .invalidRelativeChange: "Choose a change size available for this habitat setting."
        case .invalidTarget(let limits): "The target must be within \(limits)."
        case .invalidHorizon: "Choose a forecast horizon from the available options."
        case .noChange: "The planned value is already set in the active habitat."
        case .setupRequired: "Save your habitat conditions in the Habitat tab first."
        case .rosterRequired: "Add species in the Species tab before comparing forecasts."
        }
    }
}

struct TideglassScenarioVariation {
    let conditions: TideglassConditions
    let days: Int
}

struct TideglassScenarioPlan: Codable, Identifiable {
    var id = UUID()
    var name = ""
    var notes = ""
    var axis = TideglassScenarioAxis.temperature
    var adjustment = TideglassScenarioAdjustment.relative
    var direction = TideglassScenarioDirection.increase
    var increment = 1
    var target: Double?
    var days = 14

    var summary: String {
        let change: String
        switch adjustment {
        case .relative:
            change = "\(direction.rawValue) by \(axis.incrementLabel(increment))"
        case .exact:
            change = target.map { "Set to \(axis.valueLabel($0))" } ?? "Choose a target"
        }
        return "\(axis.title) · \(change) · \(days) days"
    }

    func validate() throws {
        guard TideglassScenarioOperations.horizons.contains(days) else {
            throw TideglassScenarioError.invalidHorizon
        }
        switch adjustment {
        case .relative:
            guard axis.increments.contains(increment) else {
                throw TideglassScenarioError.invalidRelativeChange
            }
        case .exact:
            guard let target, target.isFinite, axis.range.contains(target) else {
                throw TideglassScenarioOperations.targetError(axis)
            }
        }
    }

    func resolve(from baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try validate()
        switch adjustment {
        case .relative:
            return try TideglassScenarioOperations.resolve(
                axis: axis, offset: increment * direction.sign, days: days, baseline: baseline
            )
        case .exact:
            guard let target else { throw TideglassScenarioOperations.targetError(axis) }
            return try TideglassScenarioOperations.makeVariation(axis: axis, target: target, days: days, baseline: baseline)
        }
    }
}

@MainActor
@Observable
final class TideglassScenarioPlanner {
    private static let key = "tideglass.scenario-plans.v1"
    @ObservationIgnored private let defaults: UserDefaults
    private(set) var plans: [TideglassScenarioPlan]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        plans = defaults.data(forKey: Self.key)
            .flatMap { try? PropertyListDecoder().decode([TideglassScenarioPlan].self, from: $0) } ?? []
    }

    func plan(withID id: UUID) -> TideglassScenarioPlan? {
        plans.first { $0.id == id }
    }

    func save(_ input: TideglassScenarioPlan) throws {
        var plan = input
        plan.name = plan.name.trimmingCharacters(in: .whitespacesAndNewlines)
        plan.notes = plan.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !plan.name.isEmpty else { throw TideglassScenarioError.missingName }
        guard !plans.contains(where: {
            $0.id != plan.id && $0.name.compare(plan.name, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }) else { throw TideglassScenarioError.duplicateName }
        try plan.validate()

        if let index = plans.firstIndex(where: { $0.id == plan.id }) {
            var updated = plans
            updated[index] = plan
            try persist(updated)
        } else {
            try persist([plan] + plans)
        }
    }

    func remove(_ id: UUID) throws {
        try persist(plans.filter { $0.id != id })
    }

    private func persist(_ updated: [TideglassScenarioPlan]) throws {
        let data = try PropertyListEncoder().encode(updated)
        defaults.set(data, forKey: Self.key)
        plans = updated
    }
}

enum TideglassScenarioOperations {
    struct Key: Hashable {
        let offset: Int
        let days: Int
    }

    typealias Formula = @MainActor (TideglassConditions) throws -> TideglassScenarioVariation

    static let horizons = [7, 14, 21, 28, 42, 56]
    private static let recipes: [TideglassScenarioAxis: [Key: Formula]] = [
        .temperature: temperatureOperations(),
        .rainfall: rainfallOperations(),
        .fertility: fertilityOperations(),
        .shelter: shelterOperations()
    ]

    static func resolve(
        axis: TideglassScenarioAxis,
        offset: Int,
        days: Int,
        baseline: TideglassConditions
    ) throws -> TideglassScenarioVariation {
        guard let recipe = recipes[axis]?[Key(offset: offset, days: days)] else {
            throw TideglassScenarioError.invalidRelativeChange
        }
        return try recipe(baseline)
    }

    static func change(
        _ baseline: TideglassConditions,
        axis: TideglassScenarioAxis,
        offset: Int,
        days: Int
    ) throws -> TideglassScenarioVariation {
        let newValue = baseline[keyPath: axis.climateField] + Double(offset)
        return try makeVariation(axis: axis, target: newValue, days: days, baseline: baseline)
    }

    static func makeVariation(
        axis: TideglassScenarioAxis,
        target: Double,
        days: Int,
        baseline: TideglassConditions
    ) throws -> TideglassScenarioVariation {
        guard axis.range.contains(target) else { throw targetError(axis) }
        guard target != baseline[keyPath: axis.climateField] else { throw TideglassScenarioError.noChange }
        var changed = baseline
        changed[keyPath: axis.climateField] = target
        return TideglassScenarioVariation(conditions: changed, days: days)
    }

    static func targetError(_ axis: TideglassScenarioAxis) -> TideglassScenarioError {
        let valid = "\(axis.valueLabel(axis.range.lowerBound)) through \(axis.valueLabel(axis.range.upperBound))"
        return .invalidTarget(valid)
    }
}
