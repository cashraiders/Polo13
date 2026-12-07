extension TideglassScenarioOperations {
    static func temperatureOperations() -> [Key: Formula] {
        [
            Key(offset: -1, days: 7): { @MainActor baseline in try lowerTemperatureBy1For7Days(baseline) },
            Key(offset: -1, days: 14): { @MainActor baseline in try lowerTemperatureBy1For14Days(baseline) },
            Key(offset: -1, days: 21): { @MainActor baseline in try lowerTemperatureBy1For21Days(baseline) },
            Key(offset: -1, days: 28): { @MainActor baseline in try lowerTemperatureBy1For28Days(baseline) },
            Key(offset: -1, days: 42): { @MainActor baseline in try lowerTemperatureBy1For42Days(baseline) },
            Key(offset: -1, days: 56): { @MainActor baseline in try lowerTemperatureBy1For56Days(baseline) },
            Key(offset: -2, days: 7): { @MainActor baseline in try lowerTemperatureBy2For7Days(baseline) },
            Key(offset: -2, days: 14): { @MainActor baseline in try lowerTemperatureBy2For14Days(baseline) },
            Key(offset: -2, days: 21): { @MainActor baseline in try lowerTemperatureBy2For21Days(baseline) },
            Key(offset: -2, days: 28): { @MainActor baseline in try lowerTemperatureBy2For28Days(baseline) },
            Key(offset: -2, days: 42): { @MainActor baseline in try lowerTemperatureBy2For42Days(baseline) },
            Key(offset: -2, days: 56): { @MainActor baseline in try lowerTemperatureBy2For56Days(baseline) },
            Key(offset: -3, days: 7): { @MainActor baseline in try lowerTemperatureBy3For7Days(baseline) },
            Key(offset: -3, days: 14): { @MainActor baseline in try lowerTemperatureBy3For14Days(baseline) },
            Key(offset: -3, days: 21): { @MainActor baseline in try lowerTemperatureBy3For21Days(baseline) },
            Key(offset: -3, days: 28): { @MainActor baseline in try lowerTemperatureBy3For28Days(baseline) },
            Key(offset: -3, days: 42): { @MainActor baseline in try lowerTemperatureBy3For42Days(baseline) },
            Key(offset: -3, days: 56): { @MainActor baseline in try lowerTemperatureBy3For56Days(baseline) },
            Key(offset: -5, days: 7): { @MainActor baseline in try lowerTemperatureBy5For7Days(baseline) },
            Key(offset: -5, days: 14): { @MainActor baseline in try lowerTemperatureBy5For14Days(baseline) },
            Key(offset: -5, days: 21): { @MainActor baseline in try lowerTemperatureBy5For21Days(baseline) },
            Key(offset: -5, days: 28): { @MainActor baseline in try lowerTemperatureBy5For28Days(baseline) },
            Key(offset: -5, days: 42): { @MainActor baseline in try lowerTemperatureBy5For42Days(baseline) },
            Key(offset: -5, days: 56): { @MainActor baseline in try lowerTemperatureBy5For56Days(baseline) },
            Key(offset: -10, days: 7): { @MainActor baseline in try lowerTemperatureBy10For7Days(baseline) },
            Key(offset: -10, days: 14): { @MainActor baseline in try lowerTemperatureBy10For14Days(baseline) },
            Key(offset: -10, days: 21): { @MainActor baseline in try lowerTemperatureBy10For21Days(baseline) },
            Key(offset: -10, days: 28): { @MainActor baseline in try lowerTemperatureBy10For28Days(baseline) },
            Key(offset: -10, days: 42): { @MainActor baseline in try lowerTemperatureBy10For42Days(baseline) },
            Key(offset: -10, days: 56): { @MainActor baseline in try lowerTemperatureBy10For56Days(baseline) },
            Key(offset: 1, days: 7): { @MainActor baseline in try raiseTemperatureBy1For7Days(baseline) },
            Key(offset: 1, days: 14): { @MainActor baseline in try raiseTemperatureBy1For14Days(baseline) },
            Key(offset: 1, days: 21): { @MainActor baseline in try raiseTemperatureBy1For21Days(baseline) },
            Key(offset: 1, days: 28): { @MainActor baseline in try raiseTemperatureBy1For28Days(baseline) },
            Key(offset: 1, days: 42): { @MainActor baseline in try raiseTemperatureBy1For42Days(baseline) },
            Key(offset: 1, days: 56): { @MainActor baseline in try raiseTemperatureBy1For56Days(baseline) },
            Key(offset: 2, days: 7): { @MainActor baseline in try raiseTemperatureBy2For7Days(baseline) },
            Key(offset: 2, days: 14): { @MainActor baseline in try raiseTemperatureBy2For14Days(baseline) },
            Key(offset: 2, days: 21): { @MainActor baseline in try raiseTemperatureBy2For21Days(baseline) },
            Key(offset: 2, days: 28): { @MainActor baseline in try raiseTemperatureBy2For28Days(baseline) },
            Key(offset: 2, days: 42): { @MainActor baseline in try raiseTemperatureBy2For42Days(baseline) },
            Key(offset: 2, days: 56): { @MainActor baseline in try raiseTemperatureBy2For56Days(baseline) },
            Key(offset: 3, days: 7): { @MainActor baseline in try raiseTemperatureBy3For7Days(baseline) },
            Key(offset: 3, days: 14): { @MainActor baseline in try raiseTemperatureBy3For14Days(baseline) },
            Key(offset: 3, days: 21): { @MainActor baseline in try raiseTemperatureBy3For21Days(baseline) },
            Key(offset: 3, days: 28): { @MainActor baseline in try raiseTemperatureBy3For28Days(baseline) },
            Key(offset: 3, days: 42): { @MainActor baseline in try raiseTemperatureBy3For42Days(baseline) },
            Key(offset: 3, days: 56): { @MainActor baseline in try raiseTemperatureBy3For56Days(baseline) },
            Key(offset: 5, days: 7): { @MainActor baseline in try raiseTemperatureBy5For7Days(baseline) },
            Key(offset: 5, days: 14): { @MainActor baseline in try raiseTemperatureBy5For14Days(baseline) },
            Key(offset: 5, days: 21): { @MainActor baseline in try raiseTemperatureBy5For21Days(baseline) },
            Key(offset: 5, days: 28): { @MainActor baseline in try raiseTemperatureBy5For28Days(baseline) },
            Key(offset: 5, days: 42): { @MainActor baseline in try raiseTemperatureBy5For42Days(baseline) },
            Key(offset: 5, days: 56): { @MainActor baseline in try raiseTemperatureBy5For56Days(baseline) },
            Key(offset: 10, days: 7): { @MainActor baseline in try raiseTemperatureBy10For7Days(baseline) },
            Key(offset: 10, days: 14): { @MainActor baseline in try raiseTemperatureBy10For14Days(baseline) },
            Key(offset: 10, days: 21): { @MainActor baseline in try raiseTemperatureBy10For21Days(baseline) },
            Key(offset: 10, days: 28): { @MainActor baseline in try raiseTemperatureBy10For28Days(baseline) },
            Key(offset: 10, days: 42): { @MainActor baseline in try raiseTemperatureBy10For42Days(baseline) },
            Key(offset: 10, days: 56): { @MainActor baseline in try raiseTemperatureBy10For56Days(baseline) },
        ]
    }

    private static func lowerTemperatureBy1For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -1, days: 7)
    }

    private static func lowerTemperatureBy1For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -1, days: 14)
    }

    private static func lowerTemperatureBy1For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -1, days: 21)
    }

    private static func lowerTemperatureBy1For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -1, days: 28)
    }

    private static func lowerTemperatureBy1For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -1, days: 42)
    }

    private static func lowerTemperatureBy1For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -1, days: 56)
    }

    private static func lowerTemperatureBy2For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -2, days: 7)
    }

    private static func lowerTemperatureBy2For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -2, days: 14)
    }

    private static func lowerTemperatureBy2For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -2, days: 21)
    }

    private static func lowerTemperatureBy2For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -2, days: 28)
    }

    private static func lowerTemperatureBy2For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -2, days: 42)
    }

    private static func lowerTemperatureBy2For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -2, days: 56)
    }

    private static func lowerTemperatureBy3For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -3, days: 7)
    }

    private static func lowerTemperatureBy3For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -3, days: 14)
    }

    private static func lowerTemperatureBy3For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -3, days: 21)
    }

    private static func lowerTemperatureBy3For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -3, days: 28)
    }

    private static func lowerTemperatureBy3For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -3, days: 42)
    }

    private static func lowerTemperatureBy3For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -3, days: 56)
    }

    private static func lowerTemperatureBy5For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -5, days: 7)
    }

    private static func lowerTemperatureBy5For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -5, days: 14)
    }

    private static func lowerTemperatureBy5For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -5, days: 21)
    }

    private static func lowerTemperatureBy5For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -5, days: 28)
    }

    private static func lowerTemperatureBy5For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -5, days: 42)
    }

    private static func lowerTemperatureBy5For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -5, days: 56)
    }

    private static func lowerTemperatureBy10For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -10, days: 7)
    }

    private static func lowerTemperatureBy10For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -10, days: 14)
    }

    private static func lowerTemperatureBy10For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -10, days: 21)
    }

    private static func lowerTemperatureBy10For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -10, days: 28)
    }

    private static func lowerTemperatureBy10For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -10, days: 42)
    }

    private static func lowerTemperatureBy10For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: -10, days: 56)
    }

    private static func raiseTemperatureBy1For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 1, days: 7)
    }

    private static func raiseTemperatureBy1For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 1, days: 14)
    }

    private static func raiseTemperatureBy1For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 1, days: 21)
    }

    private static func raiseTemperatureBy1For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 1, days: 28)
    }

    private static func raiseTemperatureBy1For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 1, days: 42)
    }

    private static func raiseTemperatureBy1For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 1, days: 56)
    }

    private static func raiseTemperatureBy2For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 2, days: 7)
    }

    private static func raiseTemperatureBy2For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 2, days: 14)
    }

    private static func raiseTemperatureBy2For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 2, days: 21)
    }

    private static func raiseTemperatureBy2For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 2, days: 28)
    }

    private static func raiseTemperatureBy2For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 2, days: 42)
    }

    private static func raiseTemperatureBy2For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 2, days: 56)
    }

    private static func raiseTemperatureBy3For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 3, days: 7)
    }

    private static func raiseTemperatureBy3For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 3, days: 14)
    }

    private static func raiseTemperatureBy3For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 3, days: 21)
    }

    private static func raiseTemperatureBy3For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 3, days: 28)
    }

    private static func raiseTemperatureBy3For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 3, days: 42)
    }

    private static func raiseTemperatureBy3For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 3, days: 56)
    }

    private static func raiseTemperatureBy5For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 5, days: 7)
    }

    private static func raiseTemperatureBy5For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 5, days: 14)
    }

    private static func raiseTemperatureBy5For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 5, days: 21)
    }

    private static func raiseTemperatureBy5For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 5, days: 28)
    }

    private static func raiseTemperatureBy5For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 5, days: 42)
    }

    private static func raiseTemperatureBy5For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 5, days: 56)
    }

    private static func raiseTemperatureBy10For7Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 10, days: 7)
    }

    private static func raiseTemperatureBy10For14Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 10, days: 14)
    }

    private static func raiseTemperatureBy10For21Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 10, days: 21)
    }

    private static func raiseTemperatureBy10For28Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 10, days: 28)
    }

    private static func raiseTemperatureBy10For42Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 10, days: 42)
    }

    private static func raiseTemperatureBy10For56Days(_ baseline: TideglassConditions) throws -> TideglassScenarioVariation {
        try change(baseline, axis: .temperature, offset: 10, days: 56)
    }
}
