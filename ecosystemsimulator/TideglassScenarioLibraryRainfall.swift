extension TideglassScenarioOperations {
    static func rainfallOperations() -> [Key: Formula] {
        [
            Key(offset: -5, days: 7): { @MainActor baseline in try lowerRainfallBy5For7Days(baseline) },
            Key(offset: -5, days: 14): { @MainActor baseline in try lowerRainfallBy5For14Days(baseline) },
            Key(offset: -5, days: 21): { @MainActor baseline in try lowerRainfallBy5For21Days(baseline) },
            Key(offset: -5, days: 28): { @MainActor baseline in try lowerRainfallBy5For28Days(baseline) },
            Key(offset: -5, days: 42): { @MainActor baseline in try lowerRainfallBy5For42Days(baseline) },
            Key(offset: -5, days: 56): { @MainActor baseline in try lowerRainfallBy5For56Days(baseline) },
            Key(offset: -10, days: 7): { @MainActor baseline in try lowerRainfallBy10For7Days(baseline) },
            Key(offset: -10, days: 14): { @MainActor baseline in try lowerRainfallBy10For14Days(baseline) },
            Key(offset: -10, days: 21): { @MainActor baseline in try lowerRainfallBy10For21Days(baseline) },
            Key(offset: -10, days: 28): { @MainActor baseline in try lowerRainfallBy10For28Days(baseline) },
            Key(offset: -10, days: 42): { @MainActor baseline in try lowerRainfallBy10For42Days(baseline) },
            Key(offset: -10, days: 56): { @MainActor baseline in try lowerRainfallBy10For56Days(baseline) },
            Key(offset: -15, days: 7): { @MainActor baseline in try lowerRainfallBy15For7Days(baseline) },
            Key(offset: -15, days: 14): { @MainActor baseline in try lowerRainfallBy15For14Days(baseline) },
            Key(offset: -15, days: 21): { @MainActor baseline in try lowerRainfallBy15For21Days(baseline) },
            Key(offset: -15, days: 28): { @MainActor baseline in try lowerRainfallBy15For28Days(baseline) },
            Key(offset: -15, days: 42): { @MainActor baseline in try lowerRainfallBy15For42Days(baseline) },
            Key(offset: -15, days: 56): { @MainActor baseline in try lowerRainfallBy15For56Days(baseline) },
            Key(offset: -25, days: 7): { @MainActor baseline in try lowerRainfallBy25For7Days(baseline) },
            Key(offset: -25, days: 14): { @MainActor baseline in try lowerRainfallBy25For14Days(baseline) },
            Key(offset: -25, days: 21): { @MainActor baseline in try lowerRainfallBy25For21Days(baseline) },
            Key(offset: -25, days: 28): { @MainActor baseline in try lowerRainfallBy25For28Days(baseline) },
            Key(offset: -25, days: 42): { @MainActor baseline in try lowerRainfallBy25For42Days(baseline) },
            Key(offset: -25, days: 56): { @MainActor baseline in try lowerRainfallBy25For56Days(baseline) },
            Key(offset: -40, days: 7): { @MainActor baseline in try lowerRainfallBy40For7Days(baseline) },
            Key(offset: -40, days: 14): { @MainActor baseline in try lowerRainfallBy40For14Days(baseline) },
            Key(offset: -40, days: 21): { @MainActor baseline in try lowerRainfallBy40For21Days(baseline) },
            Key(offset: -40, days: 28): { @MainActor baseline in try lowerRainfallBy40For28Days(baseline) },
            Key(offset: -40, days: 42): { @MainActor baseline in try lowerRainfallBy40For42Days(baseline) },
            Key(offset: -40, days: 56): { @MainActor baseline in try lowerRainfallBy40For56Days(baseline) },
            Key(offset: 5, days: 7): { @MainActor baseline in try raiseRainfallBy5For7Days(baseline) },
            Key(offset: 5, days: 14): { @MainActor baseline in try raiseRainfallBy5For14Days(baseline) },
            Key(offset: 5, days: 21): { @MainActor baseline in try raiseRainfallBy5For21Days(baseline) },
            Key(offset: 5, days: 28): { @MainActor baseline in try raiseRainfallBy5For28Days(baseline) },
            Key(offset: 5, days: 42): { @MainActor baseline in try raiseRainfallBy5For42Days(baseline) },
            Key(offset: 5, days: 56): { @MainActor baseline in try raiseRainfallBy5For56Days(baseline) },
            Key(offset: 10, days: 7): { @MainActor baseline in try raiseRainfallBy10For7Days(baseline) },
            Key(offset: 10, days: 14): { @MainActor baseline in try raiseRainfallBy10For14Days(baseline) },
            Key(offset: 10, days: 21): { @MainActor baseline in try raiseRainfallBy10For21Days(baseline) },
            Key(offset: 10, days: 28): { @MainActor baseline in try raiseRainfallBy10For28Days(baseline) },
            Key(offset: 10, days: 42): { @MainActor baseline in try raiseRainfallBy10For42Days(baseline) },
            Key(offset: 10, days: 56): { @MainActor baseline in try raiseRainfallBy10For56Days(baseline) },
            Key(offset: 15, days: 7): { @MainActor baseline in try raiseRainfallBy15For7Days(baseline) },
            Key(offset: 15, days: 14): { @MainActor baseline in try raiseRainfallBy15For14Days(baseline) },
            Key(offset: 15, days: 21): { @MainActor baseline in try raiseRainfallBy15For21Days(baseline) },
            Key(offset: 15, days: 28): { @MainActor baseline in try raiseRainfallBy15For28Days(baseline) },
            Key(offset: 15, days: 42): { @MainActor baseline in try raiseRainfallBy15For42Days(baseline) },
            Key(offset: 15, days: 56): { @MainActor baseline in try raiseRainfallBy15For56Days(baseline) },
            Key(offset: 25, days: 7): { @MainActor baseline in try raiseRainfallBy25For7Days(baseline) },
            Key(offset: 25, days: 14): { @MainActor baseline in try raiseRainfallBy25For14Days(baseline) },
            Key(offset: 25, days: 21): { @MainActor baseline in try raiseRainfallBy25For21Days(baseline) },
            Key(offset: 25, days: 28): { @MainActor baseline in try raiseRainfallBy25For28Days(baseline) },
            Key(offset: 25, days: 42): { @MainActor baseline in try raiseRainfallBy25For42Days(baseline) },
            Key(offset: 25, days: 56): { @MainActor baseline in try raiseRainfallBy25For56Days(baseline) },
            Key(offset: 40, days: 7): { @MainActor baseline in try raiseRainfallBy40For7Days(baseline) },
            Key(offset: 40, days: 14): { @MainActor baseline in try raiseRainfallBy40For14Days(baseline) },
            Key(offset: 40, days: 21): { @MainActor baseline in try raiseRainfallBy40For21Days(baseline) },
            Key(offset: 40, days: 28): { @MainActor baseline in try raiseRainfallBy40For28Days(baseline) },
            Key(offset: 40, days: 42): { @MainActor baseline in try raiseRainfallBy40For42Days(baseline) },
            Key(offset: 40, days: 56): { @MainActor baseline in try raiseRainfallBy40For56Days(baseline) },
        ]
    }

    private static func lowerRainfallBy5For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -5, days: 7)
    }

    private static func lowerRainfallBy5For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -5, days: 14)
    }

    private static func lowerRainfallBy5For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -5, days: 21)
    }

    private static func lowerRainfallBy5For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -5, days: 28)
    }

    private static func lowerRainfallBy5For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -5, days: 42)
    }

    private static func lowerRainfallBy5For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -5, days: 56)
    }

    private static func lowerRainfallBy10For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -10, days: 7)
    }

    private static func lowerRainfallBy10For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -10, days: 14)
    }

    private static func lowerRainfallBy10For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -10, days: 21)
    }

    private static func lowerRainfallBy10For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -10, days: 28)
    }

    private static func lowerRainfallBy10For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -10, days: 42)
    }

    private static func lowerRainfallBy10For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -10, days: 56)
    }

    private static func lowerRainfallBy15For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -15, days: 7)
    }

    private static func lowerRainfallBy15For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -15, days: 14)
    }

    private static func lowerRainfallBy15For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -15, days: 21)
    }

    private static func lowerRainfallBy15For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -15, days: 28)
    }

    private static func lowerRainfallBy15For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -15, days: 42)
    }

    private static func lowerRainfallBy15For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -15, days: 56)
    }

    private static func lowerRainfallBy25For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -25, days: 7)
    }

    private static func lowerRainfallBy25For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -25, days: 14)
    }

    private static func lowerRainfallBy25For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -25, days: 21)
    }

    private static func lowerRainfallBy25For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -25, days: 28)
    }

    private static func lowerRainfallBy25For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -25, days: 42)
    }

    private static func lowerRainfallBy25For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -25, days: 56)
    }

    private static func lowerRainfallBy40For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -40, days: 7)
    }

    private static func lowerRainfallBy40For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -40, days: 14)
    }

    private static func lowerRainfallBy40For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -40, days: 21)
    }

    private static func lowerRainfallBy40For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -40, days: 28)
    }

    private static func lowerRainfallBy40For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -40, days: 42)
    }

    private static func lowerRainfallBy40For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: -40, days: 56)
    }

    private static func raiseRainfallBy5For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 5, days: 7)
    }

    private static func raiseRainfallBy5For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 5, days: 14)
    }

    private static func raiseRainfallBy5For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 5, days: 21)
    }

    private static func raiseRainfallBy5For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 5, days: 28)
    }

    private static func raiseRainfallBy5For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 5, days: 42)
    }

    private static func raiseRainfallBy5For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 5, days: 56)
    }

    private static func raiseRainfallBy10For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 10, days: 7)
    }

    private static func raiseRainfallBy10For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 10, days: 14)
    }

    private static func raiseRainfallBy10For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 10, days: 21)
    }

    private static func raiseRainfallBy10For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 10, days: 28)
    }

    private static func raiseRainfallBy10For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 10, days: 42)
    }

    private static func raiseRainfallBy10For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 10, days: 56)
    }

    private static func raiseRainfallBy15For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 15, days: 7)
    }

    private static func raiseRainfallBy15For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 15, days: 14)
    }

    private static func raiseRainfallBy15For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 15, days: 21)
    }

    private static func raiseRainfallBy15For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 15, days: 28)
    }

    private static func raiseRainfallBy15For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 15, days: 42)
    }

    private static func raiseRainfallBy15For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 15, days: 56)
    }

    private static func raiseRainfallBy25For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 25, days: 7)
    }

    private static func raiseRainfallBy25For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 25, days: 14)
    }

    private static func raiseRainfallBy25For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 25, days: 21)
    }

    private static func raiseRainfallBy25For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 25, days: 28)
    }

    private static func raiseRainfallBy25For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 25, days: 42)
    }

    private static func raiseRainfallBy25For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 25, days: 56)
    }

    private static func raiseRainfallBy40For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 40, days: 7)
    }

    private static func raiseRainfallBy40For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 40, days: 14)
    }

    private static func raiseRainfallBy40For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 40, days: 21)
    }

    private static func raiseRainfallBy40For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 40, days: 28)
    }

    private static func raiseRainfallBy40For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 40, days: 42)
    }

    private static func raiseRainfallBy40For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .rainfall, offset: 40, days: 56)
    }
}
