import Foundation

nonisolated enum TideglassAnalysisCategory: String, CaseIterable, Identifiable, Sendable {
    case population = "Population"
    case diversity = "Diversity"
    case turnover = "Turnover"
    case foodWeb = "Food Web"

    var id: Self { self }

    var icon: String {
        switch self {
        case .population: "chart.bar.xaxis"
        case .diversity: "leaf.circle"
        case .turnover: "arrow.up.arrow.down"
        case .foodWeb: "point.3.connected.trianglepath.dotted"
        }
    }
}

nonisolated enum TideglassAnalysisWindow: String, CaseIterable, Identifiable, Sendable {
    case week = "7 days"
    case fortnight = "14 days"
    case month = "30 days"
    case quarter = "90 days"
    case retained = "All retained days"

    var id: Self { self }

    var title: String {
        self == .retained ? rawValue : "Last " + rawValue
    }

    var sampleCount: Int {
        switch self {
        case .week: 7
        case .fortnight: 14
        case .month: 30
        case .quarter: 90
        case .retained: .max
        }
    }
}

nonisolated enum TideglassAnalysisUnit: Sendable {
    case individuals, averageIndividuals, species, links, averageLinks, events, percentage, index, foodUnits

    var label: String {
        switch self {
        case .individuals, .averageIndividuals: "Individuals"
        case .species: "Species"
        case .links, .averageLinks: "Links"
        case .events: "Events"
        case .percentage: "Share or relative change"
        case .index: "Index"
        case .foodUnits: "Food units per day"
        }
    }

    func format(_ value: Double) -> String {
        switch self {
        case .individuals, .species, .links, .events:
            value.formatted(.number.precision(.fractionLength(0)))
        case .percentage:
            value.formatted(.percent.precision(.fractionLength(0...1)))
        case .averageIndividuals, .averageLinks, .index, .foodUnits:
            value.formatted(.number.precision(.fractionLength(0...2)))
        }
    }

    func formatChange(_ value: Double) -> String {
        if self == .percentage {
            let points = (value * 100).formatted(.number.sign(strategy: .always(includingZero: false)).precision(.fractionLength(0...1)))
            return "\(points) pp"
        }
        return (value > 0 ? "+" : "") + format(value)
    }
}

nonisolated struct TideglassAnalysisMetricDefinition: Sendable {
    let title: String
    let category: TideglassAnalysisCategory
    let unit: TideglassAnalysisUnit
    let explanation: String

    init(_ title: String, _ category: TideglassAnalysisCategory, _ unit: TideglassAnalysisUnit, _ explanation: String) {
        self.title = title
        self.category = category
        self.unit = unit
        self.explanation = explanation
    }
}

nonisolated enum TideglassAnalysisMetric: String, CaseIterable, Identifiable, Sendable {
    case totalPopulation
    case plantPopulation
    case insectPopulation
    case animalPopulation
    case consumerPopulation
    case meanLivingPopulation
    case medianLivingPopulation
    case largestPopulation
    case smallestPopulation
    case plantShare
    case insectShare
    case animalShare
    case livingSpecies
    case livingPlantSpecies
    case livingInsectSpecies
    case livingAnimalSpecies
    case recordedSpecies
    case zeroCountSpecies
    case shannonDiversity
    case simpsonDiversity
    case pielouEvenness
    case dominantShare
    case netPopulationChange
    case growingSpecies
    case decliningSpecies
    case stableLivingSpecies
    case sumOfGains
    case sumOfLosses
    case relativePopulationChange
    case netRichnessChange
    case cumulativeExtinctions
    case dailyExtinctions
    case speciesAdded
    case speciesRemoved
    case consumersWithFood
    case consumersWithoutFood
    case foodSpeciesInUse
    case activeFeedingLinks
    case foodsPerConsumer
    case consumerFoodCoverage
    case combinedFoodDemand
    case demandWithoutFood
    case overlappingFoodSpecies
    case plantFeedingLinks

    var id: Self { self }

    var usesRosterSnapshot: Bool {
        switch self {
        case .plantPopulation, .insectPopulation, .animalPopulation, .consumerPopulation,
             .plantShare, .insectShare, .animalShare, .livingPlantSpecies, .livingInsectSpecies,
             .livingAnimalSpecies:
            true
        default:
            definition.category == .foodWeb
        }
    }

    var availabilityHint: String {
        switch self {
        case .netPopulationChange, .growingSpecies, .decliningSpecies, .stableLivingSpecies,
             .sumOfGains, .sumOfLosses, .netRichnessChange, .speciesAdded, .speciesRemoved:
            "This measure needs two consecutive recorded model days. Advance the model to record another day."
        case .relativePopulationChange:
            "This measure needs two consecutive recorded days and a positive population on the first of those days."
        case .pielouEvenness:
            "This measure needs at least two living species in a recorded day."
        case .meanLivingPopulation, .medianLivingPopulation, .largestPopulation, .smallestPopulation,
             .shannonDiversity, .simpsonDiversity, .dominantShare:
            "This measure needs at least one living species in a recorded day."
        case .plantShare, .insectShare, .animalShare:
            "This measure needs a recorded roster breakdown and at least one living species."
        case .foodsPerConsumer, .consumerFoodCoverage:
            "This measure needs a recorded food web and at least one living consumer."
        default:
            usesRosterSnapshot
                ? "This measure needs a roster snapshot from the selected days. Advance the model to record it."
                : "This window has no recorded measurements. Advance the model or choose a longer window."
        }
    }

    var definition: TideglassAnalysisMetricDefinition {
        switch self {
        case .totalPopulation:
            .init("Total population", .population, .individuals, "All recorded individuals on each model day.")
        case .plantPopulation:
            .init("Plant population", .population, .individuals, "Individuals classified as plants in each recorded roster.")
        case .insectPopulation:
            .init("Insect population", .population, .individuals, "Individuals classified as insects in each recorded roster.")
        case .animalPopulation:
            .init("Animal population", .population, .individuals, "Individuals classified as animals in each recorded roster.")
        case .consumerPopulation:
            .init("Consumer population", .population, .individuals, "The combined insect and animal populations.")
        case .meanLivingPopulation:
            .init("Average living population", .population, .averageIndividuals, "Total individuals divided by the number of living species. Days without living species have no average.")
        case .medianLivingPopulation:
            .init("Median living population", .population, .averageIndividuals, "The midpoint of living species populations after sorting them by abundance.")
        case .largestPopulation:
            .init("Largest living population", .population, .individuals, "The largest individual species count on each day. The species that leads can change over time.")
        case .smallestPopulation:
            .init("Smallest living population", .population, .individuals, "The lowest positive species count on each day. Species recorded at zero are excluded.")
        case .plantShare:
            .init("Plant share", .population, .percentage, "The fraction of all individuals recorded as plants on each model day.")
        case .insectShare:
            .init("Insect share", .population, .percentage, "The fraction of all individuals recorded as insects on each model day.")
        case .animalShare:
            .init("Animal share", .population, .percentage, "The fraction of all individuals recorded as animals on each model day.")
        case .livingSpecies:
            .init("Living species", .diversity, .species, "Species whose recorded population is greater than zero.")
        case .livingPlantSpecies:
            .init("Living plant species", .diversity, .species, "Recorded plant species with a positive population.")
        case .livingInsectSpecies:
            .init("Living insect species", .diversity, .species, "Recorded insect species with a positive population.")
        case .livingAnimalSpecies:
            .init("Living animal species", .diversity, .species, "Recorded animal species with a positive population.")
        case .recordedSpecies:
            .init("Recorded species", .diversity, .species, "All species listed in the snapshot, including species with zero individuals.")
        case .zeroCountSpecies:
            .init("Species at zero", .diversity, .species, "Species that remain recorded with zero individuals on each day.")
        case .shannonDiversity:
            .init("Shannon diversity", .diversity, .index, "Shannon’s abundance index uses the natural logarithm. Higher values reflect greater richness, greater evenness, or both.")
        case .simpsonDiversity:
            .init("Simpson diversity", .diversity, .index, "The probability that two independently sampled individuals are from different species. The index spans zero to one.")
        case .pielouEvenness:
            .init("Pielou evenness", .diversity, .index, "Shannon diversity divided by the logarithm of living species richness. One is perfectly even. At least two living species are needed.")
        case .dominantShare:
            .init("Dominant species share", .diversity, .percentage, "The share of all individuals represented by the most abundant species on each day.")
        case .netPopulationChange:
            .init("Net daily population change", .turnover, .individuals, "The total population on each model day minus the preceding day’s total.")
        case .growingSpecies:
            .init("Growing species", .turnover, .species, "Species whose populations increased since the previous day. This includes newly added species with positive counts.")
        case .decliningSpecies:
            .init("Declining species", .turnover, .species, "Species whose populations decreased since the previous day. Removing a species with a positive count is included.")
        case .stableLivingSpecies:
            .init("Stable living species", .turnover, .species, "Species that kept the same positive population as the previous day.")
        case .sumOfGains:
            .init("Sum of population gains", .turnover, .individuals, "The sum of all positive changes in species counts since the previous day.")
        case .sumOfLosses:
            .init("Sum of population losses", .turnover, .individuals, "The combined size of all decreases in species counts since the previous day, displayed as a positive value.")
        case .relativePopulationChange:
            .init("Relative population change", .turnover, .percentage, "The signed day-over-day change divided by the previous day’s population. It is undefined when that population was zero.")
        case .netRichnessChange:
            .init("Net daily richness change", .turnover, .species, "Today’s living species count minus the previous day’s living species count.")
        case .cumulativeExtinctions:
            .init("Extinctions since window start", .turnover, .events, "The running count of retained extinction events since the first day in this display window.")
        case .dailyExtinctions:
            .init("Daily extinction events", .turnover, .events, "Retained extinction events logged per day. A reintroduced species may appear again.")
        case .speciesAdded:
            .init("Species newly recorded", .turnover, .species, "Species identifiers that appear in this snapshot and were absent from the previous snapshot.")
        case .speciesRemoved:
            .init("Species removed from records", .turnover, .species, "Species identifiers present in the previous day’s snapshot and absent from this one.")
        case .consumersWithFood:
            .init("Living consumers with food", .foodWeb, .species, "Living consumers that have at least one configured food species with a positive count.")
        case .consumersWithoutFood:
            .init("Living consumers without food", .foodWeb, .species, "Living consumers whose configured diets have no species with a positive count, including consumers with empty diets.")
        case .foodSpeciesInUse:
            .init("Living food species in use", .foodWeb, .species, "Living food species that at least one living consumer is configured to eat.")
        case .activeFeedingLinks:
            .init("Available feeding links", .foodWeb, .links, "Configured connections in which both the consumer and the food have positive populations.")
        case .foodsPerConsumer:
            .init("Available foods per consumer", .foodWeb, .averageLinks, "Available feeding links divided by the number of living consumers, including those without food.")
        case .consumerFoodCoverage:
            .init("Consumer food coverage", .foodWeb, .percentage, "The fraction of living consumers that have at least one living food source.")
        case .combinedFoodDemand:
            .init("Combined food demand", .foodWeb, .foodUnits, "The population of each living consumer multiplied by its configured daily food demand, summed across consumers.")
        case .demandWithoutFood:
            .init("Food demand with no source", .foodWeb, .foodUnits, "The combined daily demand of living consumers with no living food species.")
        case .overlappingFoodSpecies:
            .init("Shared living food species", .foodWeb, .species, "Living food species present in the diets of at least two living consumers.")
        case .plantFeedingLinks:
            .init("Available plant feeding links", .foodWeb, .links, "Configured connections from living consumers to plants with positive populations.")
        }
    }
}

nonisolated struct TideglassAnalysisReport: Identifiable, Sendable {
    struct ID: Hashable {
        let metric: TideglassAnalysisMetric
        let window: TideglassAnalysisWindow
    }

    let metric: TideglassAnalysisMetric
    let window: TideglassAnalysisWindow

    var id: ID { ID(metric: metric, window: window) }
    var definition: TideglassAnalysisMetricDefinition { metric.definition }
}

enum TideglassAnalysisCatalogue {
    static let reports: [TideglassAnalysisWindow: [TideglassAnalysisReport]] = [
        .week: [
            totalPopulationWeek(),
            plantPopulationWeek(),
            insectPopulationWeek(),
            animalPopulationWeek(),
            consumerPopulationWeek(),
            meanLivingPopulationWeek(),
            medianLivingPopulationWeek(),
            largestPopulationWeek(),
            smallestPopulationWeek(),
            plantShareWeek(),
            insectShareWeek(),
            animalShareWeek(),
            livingSpeciesWeek(),
            livingPlantSpeciesWeek(),
            livingInsectSpeciesWeek(),
            livingAnimalSpeciesWeek(),
            recordedSpeciesWeek(),
            zeroCountSpeciesWeek(),
            shannonDiversityWeek(),
            simpsonDiversityWeek(),
            pielouEvennessWeek(),
            dominantShareWeek(),
            netPopulationChangeWeek(),
            growingSpeciesWeek(),
            decliningSpeciesWeek(),
            stableLivingSpeciesWeek(),
            sumOfGainsWeek(),
            sumOfLossesWeek(),
            relativePopulationChangeWeek(),
            netRichnessChangeWeek(),
            cumulativeExtinctionsWeek(),
            dailyExtinctionsWeek(),
            speciesAddedWeek(),
            speciesRemovedWeek(),
            consumersWithFoodWeek(),
            consumersWithoutFoodWeek(),
            foodSpeciesInUseWeek(),
            activeFeedingLinksWeek(),
            foodsPerConsumerWeek(),
            consumerFoodCoverageWeek(),
            combinedFoodDemandWeek(),
            demandWithoutFoodWeek(),
            overlappingFoodSpeciesWeek(),
            plantFeedingLinksWeek(),
        ],
        .fortnight: [
            totalPopulationFortnight(),
            plantPopulationFortnight(),
            insectPopulationFortnight(),
            animalPopulationFortnight(),
            consumerPopulationFortnight(),
            meanLivingPopulationFortnight(),
            medianLivingPopulationFortnight(),
            largestPopulationFortnight(),
            smallestPopulationFortnight(),
            plantShareFortnight(),
            insectShareFortnight(),
            animalShareFortnight(),
            livingSpeciesFortnight(),
            livingPlantSpeciesFortnight(),
            livingInsectSpeciesFortnight(),
            livingAnimalSpeciesFortnight(),
            recordedSpeciesFortnight(),
            zeroCountSpeciesFortnight(),
            shannonDiversityFortnight(),
            simpsonDiversityFortnight(),
            pielouEvennessFortnight(),
            dominantShareFortnight(),
            netPopulationChangeFortnight(),
            growingSpeciesFortnight(),
            decliningSpeciesFortnight(),
            stableLivingSpeciesFortnight(),
            sumOfGainsFortnight(),
            sumOfLossesFortnight(),
            relativePopulationChangeFortnight(),
            netRichnessChangeFortnight(),
            cumulativeExtinctionsFortnight(),
            dailyExtinctionsFortnight(),
            speciesAddedFortnight(),
            speciesRemovedFortnight(),
            consumersWithFoodFortnight(),
            consumersWithoutFoodFortnight(),
            foodSpeciesInUseFortnight(),
            activeFeedingLinksFortnight(),
            foodsPerConsumerFortnight(),
            consumerFoodCoverageFortnight(),
            combinedFoodDemandFortnight(),
            demandWithoutFoodFortnight(),
            overlappingFoodSpeciesFortnight(),
            plantFeedingLinksFortnight(),
        ],
        .month: [
            totalPopulationMonth(),
            plantPopulationMonth(),
            insectPopulationMonth(),
            animalPopulationMonth(),
            consumerPopulationMonth(),
            meanLivingPopulationMonth(),
            medianLivingPopulationMonth(),
            largestPopulationMonth(),
            smallestPopulationMonth(),
            plantShareMonth(),
            insectShareMonth(),
            animalShareMonth(),
            livingSpeciesMonth(),
            livingPlantSpeciesMonth(),
            livingInsectSpeciesMonth(),
            livingAnimalSpeciesMonth(),
            recordedSpeciesMonth(),
            zeroCountSpeciesMonth(),
            shannonDiversityMonth(),
            simpsonDiversityMonth(),
            pielouEvennessMonth(),
            dominantShareMonth(),
            netPopulationChangeMonth(),
            growingSpeciesMonth(),
            decliningSpeciesMonth(),
            stableLivingSpeciesMonth(),
            sumOfGainsMonth(),
            sumOfLossesMonth(),
            relativePopulationChangeMonth(),
            netRichnessChangeMonth(),
            cumulativeExtinctionsMonth(),
            dailyExtinctionsMonth(),
            speciesAddedMonth(),
            speciesRemovedMonth(),
            consumersWithFoodMonth(),
            consumersWithoutFoodMonth(),
            foodSpeciesInUseMonth(),
            activeFeedingLinksMonth(),
            foodsPerConsumerMonth(),
            consumerFoodCoverageMonth(),
            combinedFoodDemandMonth(),
            demandWithoutFoodMonth(),
            overlappingFoodSpeciesMonth(),
            plantFeedingLinksMonth(),
        ],
        .quarter: [
            totalPopulationQuarter(),
            plantPopulationQuarter(),
            insectPopulationQuarter(),
            animalPopulationQuarter(),
            consumerPopulationQuarter(),
            meanLivingPopulationQuarter(),
            medianLivingPopulationQuarter(),
            largestPopulationQuarter(),
            smallestPopulationQuarter(),
            plantShareQuarter(),
            insectShareQuarter(),
            animalShareQuarter(),
            livingSpeciesQuarter(),
            livingPlantSpeciesQuarter(),
            livingInsectSpeciesQuarter(),
            livingAnimalSpeciesQuarter(),
            recordedSpeciesQuarter(),
            zeroCountSpeciesQuarter(),
            shannonDiversityQuarter(),
            simpsonDiversityQuarter(),
            pielouEvennessQuarter(),
            dominantShareQuarter(),
            netPopulationChangeQuarter(),
            growingSpeciesQuarter(),
            decliningSpeciesQuarter(),
            stableLivingSpeciesQuarter(),
            sumOfGainsQuarter(),
            sumOfLossesQuarter(),
            relativePopulationChangeQuarter(),
            netRichnessChangeQuarter(),
            cumulativeExtinctionsQuarter(),
            dailyExtinctionsQuarter(),
            speciesAddedQuarter(),
            speciesRemovedQuarter(),
            consumersWithFoodQuarter(),
            consumersWithoutFoodQuarter(),
            foodSpeciesInUseQuarter(),
            activeFeedingLinksQuarter(),
            foodsPerConsumerQuarter(),
            consumerFoodCoverageQuarter(),
            combinedFoodDemandQuarter(),
            demandWithoutFoodQuarter(),
            overlappingFoodSpeciesQuarter(),
            plantFeedingLinksQuarter(),
        ],
        .retained: [
            totalPopulationRetained(),
            plantPopulationRetained(),
            insectPopulationRetained(),
            animalPopulationRetained(),
            consumerPopulationRetained(),
            meanLivingPopulationRetained(),
            medianLivingPopulationRetained(),
            largestPopulationRetained(),
            smallestPopulationRetained(),
            plantShareRetained(),
            insectShareRetained(),
            animalShareRetained(),
            livingSpeciesRetained(),
            livingPlantSpeciesRetained(),
            livingInsectSpeciesRetained(),
            livingAnimalSpeciesRetained(),
            recordedSpeciesRetained(),
            zeroCountSpeciesRetained(),
            shannonDiversityRetained(),
            simpsonDiversityRetained(),
            pielouEvennessRetained(),
            dominantShareRetained(),
            netPopulationChangeRetained(),
            growingSpeciesRetained(),
            decliningSpeciesRetained(),
            stableLivingSpeciesRetained(),
            sumOfGainsRetained(),
            sumOfLossesRetained(),
            relativePopulationChangeRetained(),
            netRichnessChangeRetained(),
            cumulativeExtinctionsRetained(),
            dailyExtinctionsRetained(),
            speciesAddedRetained(),
            speciesRemovedRetained(),
            consumersWithFoodRetained(),
            consumersWithoutFoodRetained(),
            foodSpeciesInUseRetained(),
            activeFeedingLinksRetained(),
            foodsPerConsumerRetained(),
            consumerFoodCoverageRetained(),
            combinedFoodDemandRetained(),
            demandWithoutFoodRetained(),
            overlappingFoodSpeciesRetained(),
            plantFeedingLinksRetained(),
        ],
    ]

    private static func totalPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .totalPopulation, window: .week)
    }

    private static func plantPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantPopulation, window: .week)
    }

    private static func insectPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectPopulation, window: .week)
    }

    private static func animalPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalPopulation, window: .week)
    }

    private static func consumerPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerPopulation, window: .week)
    }

    private static func meanLivingPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .meanLivingPopulation, window: .week)
    }

    private static func medianLivingPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .medianLivingPopulation, window: .week)
    }

    private static func largestPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .largestPopulation, window: .week)
    }

    private static func smallestPopulationWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .smallestPopulation, window: .week)
    }

    private static func plantShareWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantShare, window: .week)
    }

    private static func insectShareWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectShare, window: .week)
    }

    private static func animalShareWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalShare, window: .week)
    }

    private static func livingSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingSpecies, window: .week)
    }

    private static func livingPlantSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingPlantSpecies, window: .week)
    }

    private static func livingInsectSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingInsectSpecies, window: .week)
    }

    private static func livingAnimalSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingAnimalSpecies, window: .week)
    }

    private static func recordedSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .recordedSpecies, window: .week)
    }

    private static func zeroCountSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .zeroCountSpecies, window: .week)
    }

    private static func shannonDiversityWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .shannonDiversity, window: .week)
    }

    private static func simpsonDiversityWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .simpsonDiversity, window: .week)
    }

    private static func pielouEvennessWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .pielouEvenness, window: .week)
    }

    private static func dominantShareWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dominantShare, window: .week)
    }

    private static func netPopulationChangeWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netPopulationChange, window: .week)
    }

    private static func growingSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .growingSpecies, window: .week)
    }

    private static func decliningSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .decliningSpecies, window: .week)
    }

    private static func stableLivingSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .stableLivingSpecies, window: .week)
    }

    private static func sumOfGainsWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfGains, window: .week)
    }

    private static func sumOfLossesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfLosses, window: .week)
    }

    private static func relativePopulationChangeWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .relativePopulationChange, window: .week)
    }

    private static func netRichnessChangeWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netRichnessChange, window: .week)
    }

    private static func cumulativeExtinctionsWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .cumulativeExtinctions, window: .week)
    }

    private static func dailyExtinctionsWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dailyExtinctions, window: .week)
    }

    private static func speciesAddedWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesAdded, window: .week)
    }

    private static func speciesRemovedWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesRemoved, window: .week)
    }

    private static func consumersWithFoodWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithFood, window: .week)
    }

    private static func consumersWithoutFoodWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithoutFood, window: .week)
    }

    private static func foodSpeciesInUseWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodSpeciesInUse, window: .week)
    }

    private static func activeFeedingLinksWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .activeFeedingLinks, window: .week)
    }

    private static func foodsPerConsumerWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodsPerConsumer, window: .week)
    }

    private static func consumerFoodCoverageWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerFoodCoverage, window: .week)
    }

    private static func combinedFoodDemandWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .combinedFoodDemand, window: .week)
    }

    private static func demandWithoutFoodWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .demandWithoutFood, window: .week)
    }

    private static func overlappingFoodSpeciesWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .overlappingFoodSpecies, window: .week)
    }

    private static func plantFeedingLinksWeek() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantFeedingLinks, window: .week)
    }

    private static func totalPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .totalPopulation, window: .fortnight)
    }

    private static func plantPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantPopulation, window: .fortnight)
    }

    private static func insectPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectPopulation, window: .fortnight)
    }

    private static func animalPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalPopulation, window: .fortnight)
    }

    private static func consumerPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerPopulation, window: .fortnight)
    }

    private static func meanLivingPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .meanLivingPopulation, window: .fortnight)
    }

    private static func medianLivingPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .medianLivingPopulation, window: .fortnight)
    }

    private static func largestPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .largestPopulation, window: .fortnight)
    }

    private static func smallestPopulationFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .smallestPopulation, window: .fortnight)
    }

    private static func plantShareFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantShare, window: .fortnight)
    }

    private static func insectShareFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectShare, window: .fortnight)
    }

    private static func animalShareFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalShare, window: .fortnight)
    }

    private static func livingSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingSpecies, window: .fortnight)
    }

    private static func livingPlantSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingPlantSpecies, window: .fortnight)
    }

    private static func livingInsectSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingInsectSpecies, window: .fortnight)
    }

    private static func livingAnimalSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingAnimalSpecies, window: .fortnight)
    }

    private static func recordedSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .recordedSpecies, window: .fortnight)
    }

    private static func zeroCountSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .zeroCountSpecies, window: .fortnight)
    }

    private static func shannonDiversityFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .shannonDiversity, window: .fortnight)
    }

    private static func simpsonDiversityFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .simpsonDiversity, window: .fortnight)
    }

    private static func pielouEvennessFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .pielouEvenness, window: .fortnight)
    }

    private static func dominantShareFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dominantShare, window: .fortnight)
    }

    private static func netPopulationChangeFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netPopulationChange, window: .fortnight)
    }

    private static func growingSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .growingSpecies, window: .fortnight)
    }

    private static func decliningSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .decliningSpecies, window: .fortnight)
    }

    private static func stableLivingSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .stableLivingSpecies, window: .fortnight)
    }

    private static func sumOfGainsFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfGains, window: .fortnight)
    }

    private static func sumOfLossesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfLosses, window: .fortnight)
    }

    private static func relativePopulationChangeFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .relativePopulationChange, window: .fortnight)
    }

    private static func netRichnessChangeFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netRichnessChange, window: .fortnight)
    }

    private static func cumulativeExtinctionsFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .cumulativeExtinctions, window: .fortnight)
    }

    private static func dailyExtinctionsFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dailyExtinctions, window: .fortnight)
    }

    private static func speciesAddedFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesAdded, window: .fortnight)
    }

    private static func speciesRemovedFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesRemoved, window: .fortnight)
    }

    private static func consumersWithFoodFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithFood, window: .fortnight)
    }

    private static func consumersWithoutFoodFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithoutFood, window: .fortnight)
    }

    private static func foodSpeciesInUseFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodSpeciesInUse, window: .fortnight)
    }

    private static func activeFeedingLinksFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .activeFeedingLinks, window: .fortnight)
    }

    private static func foodsPerConsumerFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodsPerConsumer, window: .fortnight)
    }

    private static func consumerFoodCoverageFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerFoodCoverage, window: .fortnight)
    }

    private static func combinedFoodDemandFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .combinedFoodDemand, window: .fortnight)
    }

    private static func demandWithoutFoodFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .demandWithoutFood, window: .fortnight)
    }

    private static func overlappingFoodSpeciesFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .overlappingFoodSpecies, window: .fortnight)
    }

    private static func plantFeedingLinksFortnight() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantFeedingLinks, window: .fortnight)
    }

    private static func totalPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .totalPopulation, window: .month)
    }

    private static func plantPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantPopulation, window: .month)
    }

    private static func insectPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectPopulation, window: .month)
    }

    private static func animalPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalPopulation, window: .month)
    }

    private static func consumerPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerPopulation, window: .month)
    }

    private static func meanLivingPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .meanLivingPopulation, window: .month)
    }

    private static func medianLivingPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .medianLivingPopulation, window: .month)
    }

    private static func largestPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .largestPopulation, window: .month)
    }

    private static func smallestPopulationMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .smallestPopulation, window: .month)
    }

    private static func plantShareMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantShare, window: .month)
    }

    private static func insectShareMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectShare, window: .month)
    }

    private static func animalShareMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalShare, window: .month)
    }

    private static func livingSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingSpecies, window: .month)
    }

    private static func livingPlantSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingPlantSpecies, window: .month)
    }

    private static func livingInsectSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingInsectSpecies, window: .month)
    }

    private static func livingAnimalSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingAnimalSpecies, window: .month)
    }

    private static func recordedSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .recordedSpecies, window: .month)
    }

    private static func zeroCountSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .zeroCountSpecies, window: .month)
    }

    private static func shannonDiversityMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .shannonDiversity, window: .month)
    }

    private static func simpsonDiversityMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .simpsonDiversity, window: .month)
    }

    private static func pielouEvennessMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .pielouEvenness, window: .month)
    }

    private static func dominantShareMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dominantShare, window: .month)
    }

    private static func netPopulationChangeMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netPopulationChange, window: .month)
    }

    private static func growingSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .growingSpecies, window: .month)
    }

    private static func decliningSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .decliningSpecies, window: .month)
    }

    private static func stableLivingSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .stableLivingSpecies, window: .month)
    }

    private static func sumOfGainsMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfGains, window: .month)
    }

    private static func sumOfLossesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfLosses, window: .month)
    }

    private static func relativePopulationChangeMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .relativePopulationChange, window: .month)
    }

    private static func netRichnessChangeMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netRichnessChange, window: .month)
    }

    private static func cumulativeExtinctionsMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .cumulativeExtinctions, window: .month)
    }

    private static func dailyExtinctionsMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dailyExtinctions, window: .month)
    }

    private static func speciesAddedMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesAdded, window: .month)
    }

    private static func speciesRemovedMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesRemoved, window: .month)
    }

    private static func consumersWithFoodMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithFood, window: .month)
    }

    private static func consumersWithoutFoodMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithoutFood, window: .month)
    }

    private static func foodSpeciesInUseMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodSpeciesInUse, window: .month)
    }

    private static func activeFeedingLinksMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .activeFeedingLinks, window: .month)
    }

    private static func foodsPerConsumerMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodsPerConsumer, window: .month)
    }

    private static func consumerFoodCoverageMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerFoodCoverage, window: .month)
    }

    private static func combinedFoodDemandMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .combinedFoodDemand, window: .month)
    }

    private static func demandWithoutFoodMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .demandWithoutFood, window: .month)
    }

    private static func overlappingFoodSpeciesMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .overlappingFoodSpecies, window: .month)
    }

    private static func plantFeedingLinksMonth() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantFeedingLinks, window: .month)
    }

    private static func totalPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .totalPopulation, window: .quarter)
    }

    private static func plantPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantPopulation, window: .quarter)
    }

    private static func insectPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectPopulation, window: .quarter)
    }

    private static func animalPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalPopulation, window: .quarter)
    }

    private static func consumerPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerPopulation, window: .quarter)
    }

    private static func meanLivingPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .meanLivingPopulation, window: .quarter)
    }

    private static func medianLivingPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .medianLivingPopulation, window: .quarter)
    }

    private static func largestPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .largestPopulation, window: .quarter)
    }

    private static func smallestPopulationQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .smallestPopulation, window: .quarter)
    }

    private static func plantShareQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantShare, window: .quarter)
    }

    private static func insectShareQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectShare, window: .quarter)
    }

    private static func animalShareQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalShare, window: .quarter)
    }

    private static func livingSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingSpecies, window: .quarter)
    }

    private static func livingPlantSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingPlantSpecies, window: .quarter)
    }

    private static func livingInsectSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingInsectSpecies, window: .quarter)
    }

    private static func livingAnimalSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingAnimalSpecies, window: .quarter)
    }

    private static func recordedSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .recordedSpecies, window: .quarter)
    }

    private static func zeroCountSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .zeroCountSpecies, window: .quarter)
    }

    private static func shannonDiversityQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .shannonDiversity, window: .quarter)
    }

    private static func simpsonDiversityQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .simpsonDiversity, window: .quarter)
    }

    private static func pielouEvennessQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .pielouEvenness, window: .quarter)
    }

    private static func dominantShareQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dominantShare, window: .quarter)
    }

    private static func netPopulationChangeQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netPopulationChange, window: .quarter)
    }

    private static func growingSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .growingSpecies, window: .quarter)
    }

    private static func decliningSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .decliningSpecies, window: .quarter)
    }

    private static func stableLivingSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .stableLivingSpecies, window: .quarter)
    }

    private static func sumOfGainsQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfGains, window: .quarter)
    }

    private static func sumOfLossesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfLosses, window: .quarter)
    }

    private static func relativePopulationChangeQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .relativePopulationChange, window: .quarter)
    }

    private static func netRichnessChangeQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netRichnessChange, window: .quarter)
    }

    private static func cumulativeExtinctionsQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .cumulativeExtinctions, window: .quarter)
    }

    private static func dailyExtinctionsQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dailyExtinctions, window: .quarter)
    }

    private static func speciesAddedQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesAdded, window: .quarter)
    }

    private static func speciesRemovedQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesRemoved, window: .quarter)
    }

    private static func consumersWithFoodQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithFood, window: .quarter)
    }

    private static func consumersWithoutFoodQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithoutFood, window: .quarter)
    }

    private static func foodSpeciesInUseQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodSpeciesInUse, window: .quarter)
    }

    private static func activeFeedingLinksQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .activeFeedingLinks, window: .quarter)
    }

    private static func foodsPerConsumerQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodsPerConsumer, window: .quarter)
    }

    private static func consumerFoodCoverageQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerFoodCoverage, window: .quarter)
    }

    private static func combinedFoodDemandQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .combinedFoodDemand, window: .quarter)
    }

    private static func demandWithoutFoodQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .demandWithoutFood, window: .quarter)
    }

    private static func overlappingFoodSpeciesQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .overlappingFoodSpecies, window: .quarter)
    }

    private static func plantFeedingLinksQuarter() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantFeedingLinks, window: .quarter)
    }

    private static func totalPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .totalPopulation, window: .retained)
    }

    private static func plantPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantPopulation, window: .retained)
    }

    private static func insectPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectPopulation, window: .retained)
    }

    private static func animalPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalPopulation, window: .retained)
    }

    private static func consumerPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerPopulation, window: .retained)
    }

    private static func meanLivingPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .meanLivingPopulation, window: .retained)
    }

    private static func medianLivingPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .medianLivingPopulation, window: .retained)
    }

    private static func largestPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .largestPopulation, window: .retained)
    }

    private static func smallestPopulationRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .smallestPopulation, window: .retained)
    }

    private static func plantShareRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantShare, window: .retained)
    }

    private static func insectShareRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .insectShare, window: .retained)
    }

    private static func animalShareRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .animalShare, window: .retained)
    }

    private static func livingSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingSpecies, window: .retained)
    }

    private static func livingPlantSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingPlantSpecies, window: .retained)
    }

    private static func livingInsectSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingInsectSpecies, window: .retained)
    }

    private static func livingAnimalSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .livingAnimalSpecies, window: .retained)
    }

    private static func recordedSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .recordedSpecies, window: .retained)
    }

    private static func zeroCountSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .zeroCountSpecies, window: .retained)
    }

    private static func shannonDiversityRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .shannonDiversity, window: .retained)
    }

    private static func simpsonDiversityRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .simpsonDiversity, window: .retained)
    }

    private static func pielouEvennessRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .pielouEvenness, window: .retained)
    }

    private static func dominantShareRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dominantShare, window: .retained)
    }

    private static func netPopulationChangeRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netPopulationChange, window: .retained)
    }

    private static func growingSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .growingSpecies, window: .retained)
    }

    private static func decliningSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .decliningSpecies, window: .retained)
    }

    private static func stableLivingSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .stableLivingSpecies, window: .retained)
    }

    private static func sumOfGainsRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfGains, window: .retained)
    }

    private static func sumOfLossesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .sumOfLosses, window: .retained)
    }

    private static func relativePopulationChangeRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .relativePopulationChange, window: .retained)
    }

    private static func netRichnessChangeRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .netRichnessChange, window: .retained)
    }

    private static func cumulativeExtinctionsRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .cumulativeExtinctions, window: .retained)
    }

    private static func dailyExtinctionsRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .dailyExtinctions, window: .retained)
    }

    private static func speciesAddedRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesAdded, window: .retained)
    }

    private static func speciesRemovedRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .speciesRemoved, window: .retained)
    }

    private static func consumersWithFoodRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithFood, window: .retained)
    }

    private static func consumersWithoutFoodRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumersWithoutFood, window: .retained)
    }

    private static func foodSpeciesInUseRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodSpeciesInUse, window: .retained)
    }

    private static func activeFeedingLinksRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .activeFeedingLinks, window: .retained)
    }

    private static func foodsPerConsumerRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .foodsPerConsumer, window: .retained)
    }

    private static func consumerFoodCoverageRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .consumerFoodCoverage, window: .retained)
    }

    private static func combinedFoodDemandRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .combinedFoodDemand, window: .retained)
    }

    private static func demandWithoutFoodRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .demandWithoutFood, window: .retained)
    }

    private static func overlappingFoodSpeciesRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .overlappingFoodSpecies, window: .retained)
    }

    private static func plantFeedingLinksRetained() -> TideglassAnalysisReport {
        TideglassAnalysisReport(metric: .plantFeedingLinks, window: .retained)
    }

}
