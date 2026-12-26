import Foundation

struct Mix: Equatable, Sendable {
    let productML: Double
    let waterML: Double
}

/// A dilution of `waterParts` parts water to 1 part product, so 10:1 makes 11 parts in all.
struct Dilution: Sendable {
    static let presets: [Double] = [4, 10, 50, 128, 256]

    let waterParts: Double

    /// Amounts that together fill a container of `totalML`.
    func mix(totalML: Double) -> Mix {
        let product = totalML / (waterParts + 1)
        return Mix(productML: product, waterML: totalML - product)
    }
}

enum MeasureSystem: String, CaseIterable, Identifiable, Sendable {
    case imperial, metric

    var id: String { rawValue }

    var label: String {
        switch self {
        case .imperial: "IMP"
        case .metric: "Metric"
        }
    }

    var units: [VolumeUnit] {
        switch self {
        case .imperial: VolumeUnit.us
        case .metric: VolumeUnit.metric
        }
    }

    var defaultUnit: VolumeUnit {
        switch self {
        case .imperial: .fluidOunce
        case .metric: .milliliter
        }
    }
}

struct Bottle: Identifiable, Sendable {
    let name: String
    let milliliters: Double

    var id: String { name }

    init(_ amount: Double, _ unit: VolumeUnit) {
        name = "\(amount.formatted(.number.grouping(.never))) \(unit.symbol)"
        milliliters = unit.convert(amount, to: .milliliter)
    }

    static func common(in system: MeasureSystem) -> [Bottle] {
        switch system {
        case .imperial: [Bottle(16, .fluidOunce), Bottle(32, .fluidOunce), Bottle(1, .gallon)]
        case .metric: [Bottle(500, .milliliter), Bottle(750, .milliliter), Bottle(1, .liter), Bottle(5, .liter)]
        }
    }
}
