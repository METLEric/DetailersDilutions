import SwiftUI

struct DiluteView: View {
    private static let customResultID = "customResult"

    /// Not saved, so the app always opens at 10:1.
    @State private var ratioText = "10"
    @AppStorage("bottleSystem") private var bottleSystem = MeasureSystem.imperial
    @AppStorage("customSizeText") private var customText = ""
    @AppStorage("customSizeUnit") private var savedCustomUnit = VolumeUnit.fluidOunce
    /// The size as entered. Kept exactly, so switching systems back and forth never drifts.
    @AppStorage("customSizeML") private var customML = 0.0
    @State private var customEdits = 0

    private var dilution: Dilution? { parseAmount(ratioText).map(Dilution.init) }

    private var customUnit: VolumeUnit {
        bottleSystem.units.contains(savedCustomUnit) ? savedCustomUnit : bottleSystem.defaultUnit
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroller in
                List {
                    ratioSection
                    if let dilution {
                        bottlesSection(dilution)
                        customSection(dilution)
                    }
                }
                .onChange(of: customEdits) {
                    // Keep the result above the keypad while typing.
                    withAnimation { scroller.scrollTo(Self.customResultID, anchor: .center) }
                }
                .onChange(of: bottleSystem) { _, system in
                    savedCustomUnit = system.defaultUnit
                    if parseAmount(customText) != nil {
                        customText = AmountFormat.entry(VolumeUnit.milliliter.convert(customML, to: system.defaultUnit))
                    }
                }
            }
            .navigationTitle("Dilute")
            .toolbar { AppNameToolbar() }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var ratioSection: some View {
        Section {
            HStack(alignment: .firstTextBaseline) {
                AmountField(label: "Parts water", text: $ratioText)
                    .multilineTextAlignment(.trailing)
                Text(": 1")
                    .accessibilityLabel("to 1")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.largeTitle.bold().monospacedDigit())
            .listRowSeparator(.hidden)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(Dilution.presets, id: \.self) { parts in
                        let text = parts.formatted(.number)
                        Button("\(text):1") { ratioText = text }
                            .buttonStyle(.bordered)
                            .tint(parseAmount(ratioText) == parts ? Color.accentColor : .secondary)
                            .accessibilityAddTraits(parseAmount(ratioText) == parts ? .isSelected : [])
                    }
                }
            }

            if dilution == nil { AmountHint() }
        } header: {
            Text("Ratio")
        } footer: {
            if dilution != nil {
                Text("\(ratioText) parts water to 1 part product. Each mix fills the bottle.")
            }
        }
    }

    private func bottlesSection(_ dilution: Dilution) -> some View {
        Section {
            ForEach(Bottle.common(in: bottleSystem)) { bottle in
                MixRow(title: bottle.name, mix: dilution.mix(totalML: bottle.milliliters), system: bottleSystem)
            }
        } header: {
            HStack {
                Text("Common bottles")
                Spacer()
                Picker("Bottle sizes", selection: $bottleSystem) {
                    ForEach(MeasureSystem.allCases) { Text($0.label).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                .textCase(nil)
            }
        }
    }

    private func customSection(_ dilution: Dilution) -> some View {
        Section("Custom size") {
            HStack {
                AmountField(label: "Bottle size", text: Binding(get: { customText }, set: { enterCustom($0, customUnit) }))
                UnitPicker(unit: Binding(get: { customUnit }, set: { enterCustom(customText, $0) }), units: bottleSystem.units)
            }
            if parseAmount(customText) != nil {
                MixRow(title: "Your bottle", mix: dilution.mix(totalML: customML), system: bottleSystem)
                    .id(Self.customResultID)
            } else if !customText.isEmpty {
                AmountHint()
            }
        }
    }
}

private extension DiluteView {
    /// Records a size the person entered, as opposed to one converted by the IMP / Metric switch.
    func enterCustom(_ text: String, _ unit: VolumeUnit) {
        guard text != customText || unit != customUnit else { return }
        customText = text
        savedCustomUnit = unit
        if let amount = parseAmount(text) { customML = unit.convert(amount, to: .milliliter) }
        customEdits += 1
    }
}

/// One container with its product and water amounts in the chosen system.
private struct MixRow: View {
    let title: String
    let mix: Mix
    let system: MeasureSystem
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .top))
        layout {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            amount("Product", mix.productML, color: .accentColor)
            amount("Water", mix.waterML, color: .primary)
        }
        .accessibilityElement(children: .combine)
    }

    private func amount(_ label: String, _ milliliters: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(AmountFormat.pour(milliliters, in: system)).bold().foregroundStyle(color)
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
