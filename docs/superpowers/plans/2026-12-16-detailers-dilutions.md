# Detailer's Dilutions Implementation Plan

**Goal:** an iPhone app for dilution amounts and liquid conversion.
**Architecture:** pure Swift logic in `DetailersDilutions/Core`, also exposed as a Swift package so it can be tested without Xcode; SwiftUI views in `DetailersDilutions/Views`.
**Spec:** `docs/superpowers/specs/2026-12-16-detailers-dilutions-design.md`

## Review Focus
- Comma-decimal locales: "2,5" is 2.5.
- Empty, zero, negative or non-numeric input: a prompt, never bad amounts.
- Very weak mixes (128:1): small amounts keep enough decimals to measure.
- Very large input: rejected above 1,000,000.
- Large text sizes: rows stack instead of truncating.

## Tasks
- [ ] 1. Core: `VolumeUnit.convert(_:to:)`, `Dilution(waterParts:).mix(totalML:) -> Mix`, `Bottle.common`, `AmountFormat`, `parseAmount(_:locale:)`. Tests first, in `Tests/LiquidCoreTests`.
- [ ] 2. Views: `DiluteView`, `ConvertView`, two-tab app, Xcode project. Type-check, then build.
- [ ] 3. Run in the simulator; check both tabs, bad input, dark mode.
