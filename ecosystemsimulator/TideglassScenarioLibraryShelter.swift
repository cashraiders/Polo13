extension TideglassScenarioOperations {
    static func shelterOperations() -> [Key: Formula] {
        [
            Key(offset: -5, days: 7): { @MainActor baseline in try lowerShelterBy5For7Days(baseline) },
            Key(offset: -5, days: 14): { @MainActor baseline in try lowerShelterBy5For14Days(baseline) },
            Key(offset: -5, days: 21): { @MainActor baseline in try lowerShelterBy5For21Days(baseline) },
            Key(offset: -5, days: 28): { @MainActor baseline in try lowerShelterBy5For28Days(baseline) },
            Key(offset: -5, days: 42): { @MainActor baseline in try lowerShelterBy5For42Days(baseline) },
            Key(offset: -5, days: 56): { @MainActor baseline in try lowerShelterBy5For56Days(baseline) },
            Key(offset: -10, days: 7): { @MainActor baseline in try lowerShelterBy10For7Days(baseline) },
            Key(offset: -10, days: 14): { @MainActor baseline in try lowerShelterBy10For14Days(baseline) },
            Key(offset: -10, days: 21): { @MainActor baseline in try lowerShelterBy10For21Days(baseline) },
            Key(offset: -10, days: 28): { @MainActor baseline in try lowerShelterBy10For28Days(baseline) },
            Key(offset: -10, days: 42): { @MainActor baseline in try lowerShelterBy10For42Days(baseline) },
            Key(offset: -10, days: 56): { @MainActor baseline in try lowerShelterBy10For56Days(baseline) },
            Key(offset: -15, days: 7): { @MainActor baseline in try lowerShelterBy15For7Days(baseline) },
            Key(offset: -15, days: 14): { @MainActor baseline in try lowerShelterBy15For14Days(baseline) },
            Key(offset: -15, days: 21): { @MainActor baseline in try lowerShelterBy15For21Days(baseline) },
            Key(offset: -15, days: 28): { @MainActor baseline in try lowerShelterBy15For28Days(baseline) },
            Key(offset: -15, days: 42): { @MainActor baseline in try lowerShelterBy15For42Days(baseline) },
            Key(offset: -15, days: 56): { @MainActor baseline in try lowerShelterBy15For56Days(baseline) },
            Key(offset: -25, days: 7): { @MainActor baseline in try lowerShelterBy25For7Days(baseline) },
            Key(offset: -25, days: 14): { @MainActor baseline in try lowerShelterBy25For14Days(baseline) },
            Key(offset: -25, days: 21): { @MainActor baseline in try lowerShelterBy25For21Days(baseline) },
            Key(offset: -25, days: 28): { @MainActor baseline in try lowerShelterBy25For28Days(baseline) },
            Key(offset: -25, days: 42): { @MainActor baseline in try lowerShelterBy25For42Days(baseline) },
            Key(offset: -25, days: 56): { @MainActor baseline in try lowerShelterBy25For56Days(baseline) },
            Key(offset: -40, days: 7): { @MainActor baseline in try lowerShelterBy40For7Days(baseline) },
            Key(offset: -40, days: 14): { @MainActor baseline in try lowerShelterBy40For14Days(baseline) },
            Key(offset: -40, days: 21): { @MainActor baseline in try lowerShelterBy40For21Days(baseline) },
            Key(offset: -40, days: 28): { @MainActor baseline in try lowerShelterBy40For28Days(baseline) },
            Key(offset: -40, days: 42): { @MainActor baseline in try lowerShelterBy40For42Days(baseline) },
            Key(offset: -40, days: 56): { @MainActor baseline in try lowerShelterBy40For56Days(baseline) },
            Key(offset: 5, days: 7): { @MainActor baseline in try raiseShelterBy5For7Days(baseline) },
            Key(offset: 5, days: 14): { @MainActor baseline in try raiseShelterBy5For14Days(baseline) },
            Key(offset: 5, days: 21): { @MainActor baseline in try raiseShelterBy5For21Days(baseline) },
            Key(offset: 5, days: 28): { @MainActor baseline in try raiseShelterBy5For28Days(baseline) },
            Key(offset: 5, days: 42): { @MainActor baseline in try raiseShelterBy5For42Days(baseline) },
            Key(offset: 5, days: 56): { @MainActor baseline in try raiseShelterBy5For56Days(baseline) },
            Key(offset: 10, days: 7): { @MainActor baseline in try raiseShelterBy10For7Days(baseline) },
            Key(offset: 10, days: 14): { @MainActor baseline in try raiseShelterBy10For14Days(baseline) },
            Key(offset: 10, days: 21): { @MainActor baseline in try raiseShelterBy10For21Days(baseline) },
            Key(offset: 10, days: 28): { @MainActor baseline in try raiseShelterBy10For28Days(baseline) },
            Key(offset: 10, days: 42): { @MainActor baseline in try raiseShelterBy10For42Days(baseline) },
            Key(offset: 10, days: 56): { @MainActor baseline in try raiseShelterBy10For56Days(baseline) },
            Key(offset: 15, days: 7): { @MainActor baseline in try raiseShelterBy15For7Days(baseline) },
            Key(offset: 15, days: 14): { @MainActor baseline in try raiseShelterBy15For14Days(baseline) },
            Key(offset: 15, days: 21): { @MainActor baseline in try raiseShelterBy15For21Days(baseline) },
            Key(offset: 15, days: 28): { @MainActor baseline in try raiseShelterBy15For28Days(baseline) },
            Key(offset: 15, days: 42): { @MainActor baseline in try raiseShelterBy15For42Days(baseline) },
            Key(offset: 15, days: 56): { @MainActor baseline in try raiseShelterBy15For56Days(baseline) },
            Key(offset: 25, days: 7): { @MainActor baseline in try raiseShelterBy25For7Days(baseline) },
            Key(offset: 25, days: 14): { @MainActor baseline in try raiseShelterBy25For14Days(baseline) },
            Key(offset: 25, days: 21): { @MainActor baseline in try raiseShelterBy25For21Days(baseline) },
            Key(offset: 25, days: 28): { @MainActor baseline in try raiseShelterBy25For28Days(baseline) },
            Key(offset: 25, days: 42): { @MainActor baseline in try raiseShelterBy25For42Days(baseline) },
            Key(offset: 25, days: 56): { @MainActor baseline in try raiseShelterBy25For56Days(baseline) },
            Key(offset: 40, days: 7): { @MainActor baseline in try raiseShelterBy40For7Days(baseline) },
            Key(offset: 40, days: 14): { @MainActor baseline in try raiseShelterBy40For14Days(baseline) },
            Key(offset: 40, days: 21): { @MainActor baseline in try raiseShelterBy40For21Days(baseline) },
            Key(offset: 40, days: 28): { @MainActor baseline in try raiseShelterBy40For28Days(baseline) },
            Key(offset: 40, days: 42): { @MainActor baseline in try raiseShelterBy40For42Days(baseline) },
            Key(offset: 40, days: 56): { @MainActor baseline in try raiseShelterBy40For56Days(baseline) },
        ]
    }

    private static func lowerShelterBy5For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -5, days: 7)
    }

    private static func lowerShelterBy5For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -5, days: 14)
    }

    private static func lowerShelterBy5For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -5, days: 21)
    }

    private static func lowerShelterBy5For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -5, days: 28)
    }

    private static func lowerShelterBy5For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -5, days: 42)
    }

    private static func lowerShelterBy5For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -5, days: 56)
    }

    private static func lowerShelterBy10For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -10, days: 7)
    }

    private static func lowerShelterBy10For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -10, days: 14)
    }

    private static func lowerShelterBy10For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -10, days: 21)
    }

    private static func lowerShelterBy10For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -10, days: 28)
    }

    private static func lowerShelterBy10For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -10, days: 42)
    }

    private static func lowerShelterBy10For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -10, days: 56)
    }

    private static func lowerShelterBy15For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -15, days: 7)
    }

    private static func lowerShelterBy15For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -15, days: 14)
    }

    private static func lowerShelterBy15For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -15, days: 21)
    }

    private static func lowerShelterBy15For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -15, days: 28)
    }

    private static func lowerShelterBy15For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -15, days: 42)
    }

    private static func lowerShelterBy15For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -15, days: 56)
    }

    private static func lowerShelterBy25For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -25, days: 7)
    }

    private static func lowerShelterBy25For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -25, days: 14)
    }

    private static func lowerShelterBy25For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -25, days: 21)
    }

    private static func lowerShelterBy25For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -25, days: 28)
    }

    private static func lowerShelterBy25For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -25, days: 42)
    }

    private static func lowerShelterBy25For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -25, days: 56)
    }

    private static func lowerShelterBy40For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -40, days: 7)
    }

    private static func lowerShelterBy40For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -40, days: 14)
    }

    private static func lowerShelterBy40For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -40, days: 21)
    }

    private static func lowerShelterBy40For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -40, days: 28)
    }

    private static func lowerShelterBy40For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -40, days: 42)
    }

    private static func lowerShelterBy40For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: -40, days: 56)
    }

    private static func raiseShelterBy5For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 5, days: 7)
    }

    private static func raiseShelterBy5For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 5, days: 14)
    }

    private static func raiseShelterBy5For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 5, days: 21)
    }

    private static func raiseShelterBy5For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 5, days: 28)
    }

    private static func raiseShelterBy5For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 5, days: 42)
    }

    private static func raiseShelterBy5For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 5, days: 56)
    }

    private static func raiseShelterBy10For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 10, days: 7)
    }

    private static func raiseShelterBy10For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 10, days: 14)
    }

    private static func raiseShelterBy10For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 10, days: 21)
    }

    private static func raiseShelterBy10For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 10, days: 28)
    }

    private static func raiseShelterBy10For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 10, days: 42)
    }

    private static func raiseShelterBy10For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 10, days: 56)
    }

    private static func raiseShelterBy15For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 15, days: 7)
    }

    private static func raiseShelterBy15For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 15, days: 14)
    }

    private static func raiseShelterBy15For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 15, days: 21)
    }

    private static func raiseShelterBy15For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 15, days: 28)
    }

    private static func raiseShelterBy15For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 15, days: 42)
    }

    private static func raiseShelterBy15For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 15, days: 56)
    }

    private static func raiseShelterBy25For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 25, days: 7)
    }

    private static func raiseShelterBy25For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 25, days: 14)
    }

    private static func raiseShelterBy25For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 25, days: 21)
    }

    private static func raiseShelterBy25For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 25, days: 28)
    }

    private static func raiseShelterBy25For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 25, days: 42)
    }

    private static func raiseShelterBy25For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 25, days: 56)
    }

    private static func raiseShelterBy40For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 40, days: 7)
    }

    private static func raiseShelterBy40For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 40, days: 14)
    }

    private static func raiseShelterBy40For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 40, days: 21)
    }

    private static func raiseShelterBy40For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 40, days: 28)
    }

    private static func raiseShelterBy40For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 40, days: 42)
    }

    private static func raiseShelterBy40For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .shelter, offset: 40, days: 56)
    }
}
