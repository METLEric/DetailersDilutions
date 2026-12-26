import SwiftUI

struct ConvertView: View {
    @AppStorage("convertAmount") private var text = "32"
    @AppStorage("convertUnit") private var unit = VolumeUnit.fluidOunce

    var body: some View {
        NavigationStack {
            List {
                Section("Amount") {
                    HStack {
                        AmountField(label: "Amount", text: $text)
                            .font(.largeTitle.bold().monospacedDigit())
                        UnitPicker(unit: $unit, units: VolumeUnit.allCases)
                    }
                    if parseAmount(text) == nil { AmountHint() }
                }
                if let amount = parseAmount(text) {
                    results("Metric", VolumeUnit.metric, amount)
                    results("US", VolumeUnit.us, amount)
                }
            }
            .navigationTitle("Convert")
            .toolbar { AppNameToolbar() }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func results(_ title: String, _ units: [VolumeUnit], _ amount: Double) -> some View {
        Section(title) {
            ForEach(units.filter { $0 != unit }) { other in
                LabeledContent(other.name) {
                    Text(AmountFormat.converted(unit.convert(amount, to: other)))
                        .bold()
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                        .textSelection(.enabled)
                }
            }
        }
    }
}
