import Foundation

nonisolated struct TideglassPopulationObservation: Codable, Equatable, Sendable {
    let plantPopulation: Int
    let insectPopulation: Int
    let animalPopulation: Int
    let plantSpecies: Int
    let insectSpecies: Int
    let animalSpecies: Int
    let consumersWithFood: Int
    let livingFoodSpecies: Int
    let feedingLinks: Int
    let sharedFoodSpecies: Int
    let plantFeedingLinks: Int
    let totalFoodDemand: Double
    let unmetFoodDemand: Double

    var livingConsumers: Int { insectSpecies + animalSpecies }

    init(species: [TideglassSpecies], populations: [UUID: Int]) {
        let kinds = Dictionary(species.map { ($0.id, $0.kind) }, uniquingKeysWith: { first, _ in first })
        var abundance: [TideglassKind: Int] = [:]
        var richness: [TideglassKind: Int] = [:]
        var foodUses: [UUID: Int] = [:]
        var consumersWithFood = 0
        var plantLinks = 0
        var demand = 0.0
        var unmet = 0.0

        for organism in species {
            let count = populations[organism.id, default: 0]
            guard count > 0 else { continue }
            abundance[organism.kind, default: 0] += count
            richness[organism.kind, default: 0] += 1
            guard organism.kind != .plant else { continue }

            let requirement = Double(count) * organism.foodDemand
            demand += requirement
            let livingFood = organism.diet.filter { populations[$0, default: 0] > 0 }
            if livingFood.isEmpty {
                unmet += requirement
                continue
            }
            consumersWithFood += 1
            for source in livingFood {
                foodUses[source, default: 0] += 1
                if kinds[source] == .plant { plantLinks += 1 }
            }
        }

        plantPopulation = abundance[.plant, default: 0]
        insectPopulation = abundance[.insect, default: 0]
        animalPopulation = abundance[.animal, default: 0]
        plantSpecies = richness[.plant, default: 0]
        insectSpecies = richness[.insect, default: 0]
        animalSpecies = richness[.animal, default: 0]
        self.consumersWithFood = consumersWithFood
        livingFoodSpecies = foodUses.count
        feedingLinks = foodUses.values.reduce(0, +)
        sharedFoodSpecies = foodUses.values.count { $0 > 1 }
        plantFeedingLinks = plantLinks
        totalFoodDemand = demand
        unmetFoodDemand = unmet
    }

    func matches(populations: [UUID: Int]) -> Bool {
        guard populations.values.allSatisfy({ $0 >= 0 }) else { return false }
        let total = populations.values.reduce(0, +)
        let richness = populations.values.count { $0 > 0 }
        let abundanceByKind = [plantPopulation, insectPopulation, animalPopulation]
        let richnessByKind = [plantSpecies, insectSpecies, animalSpecies]
        guard zip(abundanceByKind, richnessByKind).allSatisfy({ abundance, species in
            (0...total).contains(abundance) && (0...richness).contains(species)
                && species <= abundance && (abundance == 0) == (species == 0)
        }),
            abundanceByKind.reduce(0, +) == total,
            richnessByKind.reduce(0, +) == richness,
            (0...livingConsumers).contains(consumersWithFood),
            (0...richness).contains(livingFoodSpecies),
            (0...livingFoodSpecies).contains(sharedFoodSpecies),
            consumersWithFood <= feedingLinks,
            livingFoodSpecies <= feedingLinks,
            sharedFoodSpecies <= feedingLinks - livingFoodSpecies,
            feedingLinks <= consumersWithFood * max(0, richness - 1),
            plantFeedingLinks >= 0,
            plantFeedingLinks <= min(feedingLinks, consumersWithFood * plantSpecies),
            (feedingLinks == 0) == (livingFoodSpecies == 0),
            totalFoodDemand.isFinite, unmetFoodDemand.isFinite else { return false }

        let consumerPopulation = Double(insectPopulation + animalPopulation)
        let tolerance = max(1, consumerPopulation) * 1e-9
        return totalFoodDemand >= consumerPopulation * 0.05 - tolerance
            && totalFoodDemand <= consumerPopulation * 4 + tolerance
            && unmetFoodDemand >= 0
            && unmetFoodDemand <= totalFoodDemand + tolerance
            && (consumersWithFood != livingConsumers || unmetFoodDemand <= tolerance)
            && (consumersWithFood != 0 || abs(unmetFoodDemand - totalFoodDemand) <= tolerance)
    }
}

nonisolated struct TideglassAnalysisPoint: Identifiable, Sendable {
    let day: Int
    let value: Double?
    let segment: Int

    var id: Int { day }
}

nonisolated struct TideglassAnalysisReading: Identifiable, Sendable {
    let day: Int
    let value: Double
    let segment: Int

    var id: Int { day }
}

nonisolated final class TideglassAnalysisSeries: Sendable {
    let points: [TideglassAnalysisPoint]
    let readings: [TideglassAnalysisReading]
    let isolatedReadings: [TideglassAnalysisReading]
    let pointsByDay: [Int: TideglassAnalysisPoint]

    init(points: [TideglassAnalysisPoint]) {
        self.points = points
        readings = points.compactMap { point in
            point.value.map { TideglassAnalysisReading(day: point.day, value: $0, segment: point.segment) }
        }
        var segmentCounts: [Int: Int] = [:]
        for reading in readings {
            segmentCounts[reading.segment, default: 0] += 1
        }
        isolatedReadings = readings.filter { segmentCounts[$0.segment] == 1 }
        pointsByDay = Dictionary(points.map { ($0.day, $0) }, uniquingKeysWith: { _, latest in latest })
    }
}

nonisolated struct TideglassAnalysisDataset: Equatable, Sendable {
    private struct DayContext {
        let populations: [UUID: Int]
        let previous: [UUID: Int]?
        let observation: TideglassPopulationObservation?
        let extinctionEvents: Int
        let windowExtinctions: Int

        var livingPopulations: [Int] { populations.values.filter { $0 > 0 } }
        var communitySize: Int { populations.values.reduce(0, +) }

        var shannonDiversity: Double? {
            let total = Double(communitySize)
            guard total > 0 else { return nil }
            return livingPopulations.reduce(0.0) { index, count in
                let share = Double(count) / total
                return index - share * log(share)
            }
        }

        var simpsonDiversity: Double? {
            let total = Double(communitySize)
            guard total > 0 else { return nil }
            let concentration = livingPopulations.reduce(0.0) { index, count in
                let share = Double(count) / total
                return index + share * share
            }
            return max(0, 1 - concentration)
        }

        func measure(_ metric: TideglassAnalysisMetric) -> Double? {
            switch metric {
            case .totalPopulation:
                return Double(communitySize)
            case .plantPopulation:
                return observation.map { Double($0.plantPopulation) }
            case .insectPopulation:
                return observation.map { Double($0.insectPopulation) }
            case .animalPopulation:
                return observation.map { Double($0.animalPopulation) }
            case .consumerPopulation:
                return observation.map { Double($0.animalPopulation + $0.insectPopulation) }
            case .meanLivingPopulation:
                return Self.ratio(communitySize, to: livingPopulations.count)
            case .medianLivingPopulation:
                let sortedPopulations = livingPopulations.sorted()
                guard !sortedPopulations.isEmpty else { return nil }
                let midpoint = sortedPopulations.count / 2
                if sortedPopulations.count.isMultiple(of: 2) {
                    return Double(sortedPopulations[midpoint - 1] + sortedPopulations[midpoint]) / 2
                }
                return Double(sortedPopulations[midpoint])
            case .largestPopulation:
                return livingPopulations.max().map { Double($0) }
            case .smallestPopulation:
                return livingPopulations.min().map { Double($0) }
            case .plantShare:
                return observation.flatMap { Self.ratio($0.plantPopulation, to: communitySize) }
            case .insectShare:
                return observation.flatMap { Self.ratio($0.insectPopulation, to: communitySize) }
            case .animalShare:
                return observation.flatMap { Self.ratio($0.animalPopulation, to: communitySize) }
            case .livingSpecies:
                return Double(livingPopulations.count)
            case .livingPlantSpecies:
                return observation.map { Double($0.plantSpecies) }
            case .livingInsectSpecies:
                return observation.map { Double($0.insectSpecies) }
            case .livingAnimalSpecies:
                return observation.map { Double($0.animalSpecies) }
            case .recordedSpecies:
                return Double(populations.count)
            case .zeroCountSpecies:
                return Double(populations.count - livingPopulations.count)
            case .shannonDiversity:
                return shannonDiversity
            case .simpsonDiversity:
                return simpsonDiversity
            case .pielouEvenness:
                let richness = livingPopulations.count
                guard richness > 1, let shannonDiversity else { return nil }
                return max(0, min(1, shannonDiversity / log(Double(richness))))
            case .dominantShare:
                guard let dominant = livingPopulations.max() else { return nil }
                return Self.ratio(dominant, to: communitySize)
            case .netPopulationChange:
                return previous.map { Double(communitySize - $0.values.reduce(0, +)) }
            case .growingSpecies:
                return reduceChanges { total, change in total + (change > 0 ? 1 : 0) }
            case .decliningSpecies:
                return reduceChanges { total, change in total + (change < 0 ? 1 : 0) }
            case .stableLivingSpecies:
                return previous.map { before in
                    Double(populations.count { $0.value > 0 && $0.value == before[$0.key] })
                }
            case .sumOfGains:
                return reduceChanges { total, change in total + max(0, change) }
            case .sumOfLosses:
                return reduceChanges { total, change in total - min(0, change) }
            case .relativePopulationChange:
                guard let previous else { return nil }
                let before = previous.values.reduce(0, +)
                return Self.ratio(communitySize - before, to: before)
            case .netRichnessChange:
                return previous.map { Double(livingPopulations.count - $0.values.count { $0 > 0 }) }
            case .cumulativeExtinctions:
                return Double(windowExtinctions)
            case .dailyExtinctions:
                return Double(extinctionEvents)
            case .speciesAdded:
                return previous.map { before in Double(populations.keys.count { before[$0] == nil }) }
            case .speciesRemoved:
                return previous.map { before in Double(before.keys.count { populations[$0] == nil }) }
            case .consumersWithFood:
                return observation.map { Double($0.consumersWithFood) }
            case .consumersWithoutFood:
                return observation.map { Double($0.livingConsumers - $0.consumersWithFood) }
            case .foodSpeciesInUse:
                return observation.map { Double($0.livingFoodSpecies) }
            case .activeFeedingLinks:
                return observation.map { Double($0.feedingLinks) }
            case .foodsPerConsumer:
                return observation.flatMap { Self.ratio($0.feedingLinks, to: $0.livingConsumers) }
            case .consumerFoodCoverage:
                return observation.flatMap { Self.ratio($0.consumersWithFood, to: $0.livingConsumers) }
            case .combinedFoodDemand:
                return observation?.totalFoodDemand
            case .demandWithoutFood:
                return observation?.unmetFoodDemand
            case .overlappingFoodSpecies:
                return observation.map { Double($0.sharedFoodSpecies) }
            case .plantFeedingLinks:
                return observation.map { Double($0.plantFeedingLinks) }
            }
        }

        private func reduceChanges(_ accumulate: (Int, Int) -> Int) -> Double? {
            guard let previous else { return nil }
            var result = populations.reduce(0) { total, entry in
                accumulate(total, entry.value - previous[entry.key, default: 0])
            }
            for (id, count) in previous where populations[id] == nil {
                result = accumulate(result, -count)
            }
            return Double(result)
        }

        private static func ratio(_ count: Int, to total: Int) -> Double? {
            guard total > 0 else { return nil }
            return Double(count) / Double(total)
        }
    }

    private let history: [TideglassSample]
    private let species: [TideglassSpecies]
    private let extinctions: [TideglassExtinction]

    var recordedDays: Int {
        guard history.first?.populations.isEmpty == true else { return history.count }
        let eventDays = Set(extinctions.map(\.day))
        return history.drop { sample in
            sample.populations.isEmpty && !eventDays.contains(sample.day)
        }.count
    }

    @MainActor
    init(lab: TideglassLab) {
        self.init(
            history: lab.history,
            species: lab.species,
            extinctions: lab.extinctions
        )
    }

    init(
        history: [TideglassSample],
        species: [TideglassSpecies],
        extinctions: [TideglassExtinction]
    ) {
        self.history = history
        self.species = species
        self.extinctions = extinctions
    }

    @concurrent
    func measure(for report: TideglassAnalysisReport) async -> TideglassAnalysisSeries {
        series(for: report)
    }

    func series(for report: TideglassAnalysisReport) -> TideglassAnalysisSeries {
        var extinctionCounts: [Int: Int] = [:]
        for event in extinctions {
            extinctionCounts[event.day, default: 0] += 1
        }
        let history = history.drop { sample in
            sample.populations.isEmpty && extinctionCounts[sample.day] == nil
        }
        let latestObservation = history.last.map { sample in
            sample.observation ?? TideglassPopulationObservation(species: species, populations: sample.populations)
        }

        let latestDay = history.last?.day ?? 0
        let earliestDay = report.window == .retained ? 0 : max(0, latestDay - (report.window.sampleCount - 1))
        let start = history.firstIndex { $0.day >= earliestDay } ?? history.endIndex
        var windowExtinctions = 0
        var segment = 0
        let points = history.indices.suffix(from: start).map { index in
            let sample = history[index]
            let extinctionEvents = extinctionCounts[sample.day, default: 0]
            windowExtinctions += extinctionEvents
            let priorSample = index > history.startIndex ? history[index - 1] : nil
            let isConsecutive = sample.day > 0 && priorSample?.day == sample.day - 1
            if index > start && !isConsecutive { segment += 1 }
            let context = DayContext(
                populations: sample.populations,
                previous: isConsecutive ? priorSample?.populations : nil,
                observation: sample.observation ?? (index == history.endIndex - 1 ? latestObservation : nil),
                extinctionEvents: extinctionEvents,
                windowExtinctions: windowExtinctions
            )
            let value = context.measure(report.metric)
            let point = TideglassAnalysisPoint(day: sample.day, value: value, segment: segment)
            if value == nil { segment += 1 }
            return point
        }
        return TideglassAnalysisSeries(points: points)
    }
}
