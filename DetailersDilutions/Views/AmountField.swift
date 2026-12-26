import SwiftUI

/// A number entry with a decimal keypad and a Done button to dismiss it.
struct AmountField: View {
    let label: String
    @Binding var text: String
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(label, text: $text, prompt: Text("0"))
            .focused($isFocused)
            .accessibilityLabel(label)
            #if os(iOS)
            .keyboardType(.decimalPad)
            .onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) { note in
                // Select the old number so typing replaces it, instead of adding digits to it.
                // Deferred because the tap places the cursor after editing begins.
                guard let field = note.object as? UITextField else { return }
                DispatchQueue.main.async {
                    field.selectedTextRange = field.textRange(from: field.beginningOfDocument, to: field.endOfDocument)
                }
            }
            #endif
            .toolbar {
                if isFocused {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") { isFocused = false }
                            .font(.body.bold())
                    }
                }
            }
    }
}

struct UnitPicker: View {
    @Binding var unit: VolumeUnit
    let units: [VolumeUnit]

    var body: some View {
        Picker("Unit", selection: $unit) {
            let metric = units.filter(VolumeUnit.metric.contains)
            let us = units.filter(VolumeUnit.us.contains)
            if metric.isEmpty || us.isEmpty {
                options(units)
            } else {
                Section("Metric") { options(metric) }
                Section("US") { options(us) }
            }
        }
        .labelsHidden()
        .pickerStyle(.menu)
    }

    private func options(_ units: [VolumeUnit]) -> some View {
        ForEach(units) { Text($0.name).tag($0) }
    }
}

/// Shown in place of results when the typed amount can't be used.
struct AmountHint: View {
    var body: some View {
        Text("Enter a number above 0, up to \(maximumAmount.formatted(.number)).")
            .foregroundStyle(.secondary)
    }
}
