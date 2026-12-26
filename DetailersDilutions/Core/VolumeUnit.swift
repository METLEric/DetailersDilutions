import Foundation

/// Liquid volume units. Imperial-style units are US customary measures.
enum VolumeUnit: String, CaseIterable, Identifiable, Sendable {
    case milliliter, liter
    case fluidOunce, pint, quart, gallon

    static let metric: [VolumeUnit] = [.milliliter, .liter]
    static let us: [VolumeUnit] = [.fluidOunce, .pint, .quart, .gallon]

    var id: String { rawValue }

    var milliliters: Double {
        let gallon = 3785.411784 // exact by definition
        switch self {
        case .milliliter: return 1
        case .liter: return 1000
        case .fluidOunce: return gallon / 128
        case .pint: return gallon / 8
        case .quart: return gallon / 4
        case .gallon: return gallon
        }
    }

    var name: String {
        switch self {
        case .milliliter: "Milliliters"
        case .liter: "Liters"
        case .fluidOunce: "Fluid ounces"
        case .pint: "Pints"
        case .quart: "Quarts"
        case .gallon: "Gallons"
        }
    }

    var symbol: String {
        switch self {
        case .milliliter: "mL"
        case .liter: "L"
        case .fluidOunce: "oz"
        case .pint: "pt"
        case .quart: "qt"
        case .gallon: "gal"
        }
    }

    func convert(_ value: Double, to other: VolumeUnit) -> Double {
        self == other ? value : value * milliliters / other.milliliters
    }
}
