# Detailer's Dilutions: design (approved 2026-12-16)

**Intent:** standing with an empty bottle and a concentrate, see how much to pour, in metric and US units. Also convert liquid volumes.

**Ratio:** N:1 means N parts water to 1 part product. Product + water = a full bottle (product = total / (N + 1)).

**Dilute tab (first):** ratio entry plus presets 4, 10, 50, 128, 256. An IMP / Metric switch (remembered, starts on IMP) picks which bottles are listed and whether product and water show in oz or mL: 16, 32 oz, 1 gal, 500 mL, 750 mL, 1 L, 5 L, and a custom size, entered in mL on Metric and fl oz on IMP (other units of that system can be picked; switching converts the size).

**Convert tab:** amount + unit, shown in all others: mL, L, fl oz, pints, quarts, gallons.

**Constraints:** US measures. SwiftUI, iOS 17+, offline, no accounts, no dependencies. Always opens at 10:1.

**Non-goals:** UK measures, saved recipes, sync.

**Approaches:** native SwiftUI (picked: best fit for a small offline iPhone app); cross-platform or web app (adds tooling, no benefit for iPhone only).
