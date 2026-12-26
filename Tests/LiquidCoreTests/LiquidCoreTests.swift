import Foundation
import Testing
@testable import LiquidCore

private let us = Locale(identifier: "en_US")
private let germany = Locale(identifier: "de_DE")

private func close(_ a: Double, _ b: Double, within tolerance: Double = 0.001) -> Bool {
    abs(a - b) <= tolerance
}

@Test func convertsBetweenMetricAndUS() {
    #expect(close(VolumeUnit.fluidOunce.convert(32, to: .milliliter), 946.353))
    #expect(close(VolumeUnit.liter.convert(1, to: .fluidOunce), 33.814))
    #expect(close(VolumeUnit.gallon.convert(1, to: .liter), 3.785))
}

@Test func usUnitsRelateExactly() {
    let expected: [(VolumeUnit, Double)] = [
        (.quart, 4), (.pint, 8), (.fluidOunce, 128),
    ]
    for (unit, count) in expected {
        #expect(close(VolumeUnit.gallon.convert(1, to: unit), count, within: 1e-9))
    }
}

@Test func tenToOneFillsA32OunceBottle() {
    let mix = Dilution(waterParts: 10).mix(totalML: VolumeUnit.fluidOunce.convert(32, to: .milliliter))
    #expect(close(mix.productML, 86.032))
    #expect(close(mix.waterML, 860.321))
}

@Test func productAndWaterAlwaysFillTheBottle() {
    for bottle in MeasureSystem.allCases.flatMap(Bottle.common) {
        for parts in [0.5, 4, 10, 50, 128, 256] {
            let mix = Dilution(waterParts: parts).mix(totalML: bottle.milliliters)
            #expect(close(mix.productML + mix.waterML, bottle.milliliters, within: 1e-6))
            #expect(close(mix.waterML / mix.productML, parts, within: 1e-6))
        }
    }
}

@Test func listsTheAgreedBottles() {
    #expect(Bottle.common(in: .imperial).map(\.name) == ["16 oz", "32 oz", "1 gal"])
    #expect(Bottle.common(in: .metric).map(\.name) == ["500 mL", "750 mL", "1 L", "5 L"])
}

@Test func offersTheAgreedRatios() {
    #expect(Dilution.presets == [4, 10, 50, 128, 256])
}

@Test func formatsPourAmounts() {
    let mix = Dilution(waterParts: 10).mix(totalML: VolumeUnit.fluidOunce.convert(32, to: .milliliter))
    #expect(AmountFormat.ounces(fromML: mix.productML, locale: us) == "2.9 oz")
    #expect(AmountFormat.milliliters(mix.productML, locale: us) == "86 mL")
}

@Test func amountsFollowTheMeasureSystem() {
    let mix = Dilution(waterParts: 10).mix(totalML: 1000)
    #expect(AmountFormat.pour(mix.productML, in: .imperial, locale: us) == "3.1 oz")
    #expect(AmountFormat.pour(mix.productML, in: .metric, locale: us) == "91 mL")
}

@Test func eachSystemHasItsOwnUnits() {
    #expect(MeasureSystem.imperial.defaultUnit == .fluidOunce)
    #expect(MeasureSystem.metric.defaultUnit == .milliliter)
    #expect(MeasureSystem.metric.units == [.milliliter, .liter])
    #expect(MeasureSystem.imperial.units == [.fluidOunce, .pint, .quart, .gallon])
}

@Test func convertedSizesCanBeReadBackAsInput() {
    #expect(AmountFormat.entry(1242.088, locale: us) == "1242")
    #expect(AmountFormat.entry(42, locale: us) == "42")
    #expect(AmountFormat.entry(16.907, locale: us) == "16.9")
    #expect(AmountFormat.entry(0.00338, locale: us) == "0.0034")
    #expect(parseAmount(AmountFormat.entry(16.907, locale: germany), locale: germany) == 16.9)
}

@Test func weakMixesKeepMeasurableDecimals() {
    let mix = Dilution(waterParts: 128).mix(totalML: VolumeUnit.fluidOunce.convert(16, to: .milliliter))
    #expect(AmountFormat.ounces(fromML: mix.productML, locale: us) == "0.12 oz")
    #expect(AmountFormat.milliliters(mix.productML, locale: us) == "3.7 mL")

    let weakest = Dilution(waterParts: 256).mix(totalML: VolumeUnit.fluidOunce.convert(16, to: .milliliter))
    #expect(AmountFormat.ounces(fromML: weakest.productML, locale: us) == "0.06 oz")
    #expect(AmountFormat.milliliters(weakest.productML, locale: us) == "1.8 mL")
}

@Test func formatsConversions() {
    #expect(AmountFormat.converted(946.352946, locale: us) == "946.35")
    #expect(AmountFormat.converted(128, locale: us) == "128")
    #expect(AmountFormat.converted(0.000264172, locale: us) == "0.00026417")
    #expect(AmountFormat.converted(1_234_567.8, locale: us) == "1,234,568")
}

@Test func parsesInputInTheUsersLocale() {
    #expect(parseAmount("10", locale: us) == 10)
    #expect(parseAmount(" 2.5 ", locale: us) == 2.5)
    #expect(parseAmount("1,000", locale: us) == 1000)
    #expect(parseAmount("2,5", locale: germany) == 2.5)
}

@Test(arguments: ["", " ", "0", "-5", "abc", ".", "1.2.3", "1e5", "nan", "1000001"])
func rejectsUnusableInput(_ text: String) {
    #expect(parseAmount(text, locale: us) == nil)
}
