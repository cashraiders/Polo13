extension TideglassScenarioOperations {
    static func fertilityOperations() -> [Key: Formula] {
        [
            Key(offset: -5, days: 7): { @MainActor baseline in try lowerFertilityBy5For7Days(baseline) },
            Key(offset: -5, days: 14): { @MainActor baseline in try lowerFertilityBy5For14Days(baseline) },
            Key(offset: -5, days: 21): { @MainActor baseline in try lowerFertilityBy5For21Days(baseline) },
            Key(offset: -5, days: 28): { @MainActor baseline in try lowerFertilityBy5For28Days(baseline) },
            Key(offset: -5, days: 42): { @MainActor baseline in try lowerFertilityBy5For42Days(baseline) },
            Key(offset: -5, days: 56): { @MainActor baseline in try lowerFertilityBy5For56Days(baseline) },
            Key(offset: -10, days: 7): { @MainActor baseline in try lowerFertilityBy10For7Days(baseline) },
            Key(offset: -10, days: 14): { @MainActor baseline in try lowerFertilityBy10For14Days(baseline) },
            Key(offset: -10, days: 21): { @MainActor baseline in try lowerFertilityBy10For21Days(baseline) },
            Key(offset: -10, days: 28): { @MainActor baseline in try lowerFertilityBy10For28Days(baseline) },
            Key(offset: -10, days: 42): { @MainActor baseline in try lowerFertilityBy10For42Days(baseline) },
            Key(offset: -10, days: 56): { @MainActor baseline in try lowerFertilityBy10For56Days(baseline) },
            Key(offset: -15, days: 7): { @MainActor baseline in try lowerFertilityBy15For7Days(baseline) },
            Key(offset: -15, days: 14): { @MainActor baseline in try lowerFertilityBy15For14Days(baseline) },
            Key(offset: -15, days: 21): { @MainActor baseline in try lowerFertilityBy15For21Days(baseline) },
            Key(offset: -15, days: 28): { @MainActor baseline in try lowerFertilityBy15For28Days(baseline) },
            Key(offset: -15, days: 42): { @MainActor baseline in try lowerFertilityBy15For42Days(baseline) },
            Key(offset: -15, days: 56): { @MainActor baseline in try lowerFertilityBy15For56Days(baseline) },
            Key(offset: -25, days: 7): { @MainActor baseline in try lowerFertilityBy25For7Days(baseline) },
            Key(offset: -25, days: 14): { @MainActor baseline in try lowerFertilityBy25For14Days(baseline) },
            Key(offset: -25, days: 21): { @MainActor baseline in try lowerFertilityBy25For21Days(baseline) },
            Key(offset: -25, days: 28): { @MainActor baseline in try lowerFertilityBy25For28Days(baseline) },
            Key(offset: -25, days: 42): { @MainActor baseline in try lowerFertilityBy25For42Days(baseline) },
            Key(offset: -25, days: 56): { @MainActor baseline in try lowerFertilityBy25For56Days(baseline) },
            Key(offset: -40, days: 7): { @MainActor baseline in try lowerFertilityBy40For7Days(baseline) },
            Key(offset: -40, days: 14): { @MainActor baseline in try lowerFertilityBy40For14Days(baseline) },
            Key(offset: -40, days: 21): { @MainActor baseline in try lowerFertilityBy40For21Days(baseline) },
            Key(offset: -40, days: 28): { @MainActor baseline in try lowerFertilityBy40For28Days(baseline) },
            Key(offset: -40, days: 42): { @MainActor baseline in try lowerFertilityBy40For42Days(baseline) },
            Key(offset: -40, days: 56): { @MainActor baseline in try lowerFertilityBy40For56Days(baseline) },
            Key(offset: 5, days: 7): { @MainActor baseline in try raiseFertilityBy5For7Days(baseline) },
            Key(offset: 5, days: 14): { @MainActor baseline in try raiseFertilityBy5For14Days(baseline) },
            Key(offset: 5, days: 21): { @MainActor baseline in try raiseFertilityBy5For21Days(baseline) },
            Key(offset: 5, days: 28): { @MainActor baseline in try raiseFertilityBy5For28Days(baseline) },
            Key(offset: 5, days: 42): { @MainActor baseline in try raiseFertilityBy5For42Days(baseline) },
            Key(offset: 5, days: 56): { @MainActor baseline in try raiseFertilityBy5For56Days(baseline) },
            Key(offset: 10, days: 7): { @MainActor baseline in try raiseFertilityBy10For7Days(baseline) },
            Key(offset: 10, days: 14): { @MainActor baseline in try raiseFertilityBy10For14Days(baseline) },
            Key(offset: 10, days: 21): { @MainActor baseline in try raiseFertilityBy10For21Days(baseline) },
            Key(offset: 10, days: 28): { @MainActor baseline in try raiseFertilityBy10For28Days(baseline) },
            Key(offset: 10, days: 42): { @MainActor baseline in try raiseFertilityBy10For42Days(baseline) },
            Key(offset: 10, days: 56): { @MainActor baseline in try raiseFertilityBy10For56Days(baseline) },
            Key(offset: 15, days: 7): { @MainActor baseline in try raiseFertilityBy15For7Days(baseline) },
            Key(offset: 15, days: 14): { @MainActor baseline in try raiseFertilityBy15For14Days(baseline) },
            Key(offset: 15, days: 21): { @MainActor baseline in try raiseFertilityBy15For21Days(baseline) },
            Key(offset: 15, days: 28): { @MainActor baseline in try raiseFertilityBy15For28Days(baseline) },
            Key(offset: 15, days: 42): { @MainActor baseline in try raiseFertilityBy15For42Days(baseline) },
            Key(offset: 15, days: 56): { @MainActor baseline in try raiseFertilityBy15For56Days(baseline) },
            Key(offset: 25, days: 7): { @MainActor baseline in try raiseFertilityBy25For7Days(baseline) },
            Key(offset: 25, days: 14): { @MainActor baseline in try raiseFertilityBy25For14Days(baseline) },
            Key(offset: 25, days: 21): { @MainActor baseline in try raiseFertilityBy25For21Days(baseline) },
            Key(offset: 25, days: 28): { @MainActor baseline in try raiseFertilityBy25For28Days(baseline) },
            Key(offset: 25, days: 42): { @MainActor baseline in try raiseFertilityBy25For42Days(baseline) },
            Key(offset: 25, days: 56): { @MainActor baseline in try raiseFertilityBy25For56Days(baseline) },
            Key(offset: 40, days: 7): { @MainActor baseline in try raiseFertilityBy40For7Days(baseline) },
            Key(offset: 40, days: 14): { @MainActor baseline in try raiseFertilityBy40For14Days(baseline) },
            Key(offset: 40, days: 21): { @MainActor baseline in try raiseFertilityBy40For21Days(baseline) },
            Key(offset: 40, days: 28): { @MainActor baseline in try raiseFertilityBy40For28Days(baseline) },
            Key(offset: 40, days: 42): { @MainActor baseline in try raiseFertilityBy40For42Days(baseline) },
            Key(offset: 40, days: 56): { @MainActor baseline in try raiseFertilityBy40For56Days(baseline) },
        ]
    }

    private static func lowerFertilityBy5For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -5, days: 7)
    }

    private static func lowerFertilityBy5For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -5, days: 14)
    }

    private static func lowerFertilityBy5For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -5, days: 21)
    }

    private static func lowerFertilityBy5For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -5, days: 28)
    }

    private static func lowerFertilityBy5For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -5, days: 42)
    }

    private static func lowerFertilityBy5For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -5, days: 56)
    }

    private static func lowerFertilityBy10For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -10, days: 7)
    }

    private static func lowerFertilityBy10For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -10, days: 14)
    }

    private static func lowerFertilityBy10For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -10, days: 21)
    }

    private static func lowerFertilityBy10For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -10, days: 28)
    }

    private static func lowerFertilityBy10For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -10, days: 42)
    }

    private static func lowerFertilityBy10For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -10, days: 56)
    }

    private static func lowerFertilityBy15For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -15, days: 7)
    }

    private static func lowerFertilityBy15For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -15, days: 14)
    }

    private static func lowerFertilityBy15For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -15, days: 21)
    }

    private static func lowerFertilityBy15For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -15, days: 28)
    }

    private static func lowerFertilityBy15For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -15, days: 42)
    }

    private static func lowerFertilityBy15For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -15, days: 56)
    }

    private static func lowerFertilityBy25For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -25, days: 7)
    }

    private static func lowerFertilityBy25For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -25, days: 14)
    }

    private static func lowerFertilityBy25For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -25, days: 21)
    }

    private static func lowerFertilityBy25For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -25, days: 28)
    }

    private static func lowerFertilityBy25For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -25, days: 42)
    }

    private static func lowerFertilityBy25For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -25, days: 56)
    }

    private static func lowerFertilityBy40For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -40, days: 7)
    }

    private static func lowerFertilityBy40For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -40, days: 14)
    }

    private static func lowerFertilityBy40For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -40, days: 21)
    }

    private static func lowerFertilityBy40For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -40, days: 28)
    }

    private static func lowerFertilityBy40For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -40, days: 42)
    }

    private static func lowerFertilityBy40For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: -40, days: 56)
    }

    private static func raiseFertilityBy5For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 5, days: 7)
    }

    private static func raiseFertilityBy5For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 5, days: 14)
    }

    private static func raiseFertilityBy5For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 5, days: 21)
    }

    private static func raiseFertilityBy5For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 5, days: 28)
    }

    private static func raiseFertilityBy5For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 5, days: 42)
    }

    private static func raiseFertilityBy5For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 5, days: 56)
    }

    private static func raiseFertilityBy10For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 10, days: 7)
    }

    private static func raiseFertilityBy10For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 10, days: 14)
    }

    private static func raiseFertilityBy10For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 10, days: 21)
    }

    private static func raiseFertilityBy10For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 10, days: 28)
    }

    private static func raiseFertilityBy10For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 10, days: 42)
    }

    private static func raiseFertilityBy10For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 10, days: 56)
    }

    private static func raiseFertilityBy15For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 15, days: 7)
    }

    private static func raiseFertilityBy15For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 15, days: 14)
    }

    private static func raiseFertilityBy15For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 15, days: 21)
    }

    private static func raiseFertilityBy15For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 15, days: 28)
    }

    private static func raiseFertilityBy15For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 15, days: 42)
    }

    private static func raiseFertilityBy15For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 15, days: 56)
    }

    private static func raiseFertilityBy25For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 25, days: 7)
    }

    private static func raiseFertilityBy25For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 25, days: 14)
    }

    private static func raiseFertilityBy25For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 25, days: 21)
    }

    private static func raiseFertilityBy25For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 25, days: 28)
    }

    private static func raiseFertilityBy25For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 25, days: 42)
    }

    private static func raiseFertilityBy25For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 25, days: 56)
    }

    private static func raiseFertilityBy40For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 40, days: 7)
    }

    private static func raiseFertilityBy40For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 40, days: 14)
    }

    private static func raiseFertilityBy40For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 40, days: 21)
    }

    private static func raiseFertilityBy40For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 40, days: 28)
    }

    private static func raiseFertilityBy40For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 40, days: 42)
    }

    private static func raiseFertilityBy40For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .fertility, offset: 40, days: 56)
    }
}
