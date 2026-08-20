# Build Notes — Phase 1

**App:** IFTA Ledger  
**Date:** 2026-08-20  
**Status:** MVP implemented; simulator **BUILD SUCCEEDED** (`generic/platform=iOS Simulator`)

---

## How to open & run

1. Open `IFTALedger.xcodeproj` in Xcode  
2. Select an iPhone simulator or device  
3. Scheme **IFTALedger** already points StoreKit config to `IFTALedger/Store/Products.storekit`  
4. Run (⌘R)  
5. Complete onboarding → on paywall use **Debug Unlock** (DEBUG builds) or StoreKit purchase of `com.iftledger.app.unlock`

Regenerate project after folder changes:

```bash
xcodegen generate
```

Set your **Team** in Signing & Capabilities before device/TestFlight builds.

---

## What shipped in Phase 1

| Area | Implementation |
|------|----------------|
| Persistence | SwiftData: mileage, fuel, tax rates, vehicle, settings |
| Miles log | Manual jurisdiction miles; edit/delete; quarter filter |
| Fuel log | Manual jurisdiction gallons; diesel/gasoline; price/total/vendor |
| Calculator | Fleet MPG, taxable gallons, net taxable, tax/credit per jurisdiction |
| Rates | Seed illustrative rates for all jurisdictions; fully editable + surcharge |
| Quarter | Year + Q1–Q4 picker shared across Home / Miles / Fuel / Report |
| Deadlines | Filing deadline on Home; local notifications (14d / 3d) opt-in |
| Export | PDF (PDFKit) + CSV summary via Share Sheet |
| IAP | StoreKit 2 non-consumable `$14.99` product ID `com.iftledger.app.unlock` + Restore |
| UX | Large primary buttons, dark mode (system), 5-tab IA |
| Localization | **English + Turkish** (`Localizable.xcstrings` + in-app language picker) |
| Onboarding | 3 screens + paywall |

---

## Architecture

```
IFTALedgerApp
 └─ RootView (onboarding → paywall → MainTabView)
      ├─ HomeView
      ├─ MilesListView / MileageEditorView
      ├─ FuelListView / FuelEditorView
      ├─ ReportView (PDF/CSV)
      └─ SettingsView / RatesListView
Services: IFTACalculator, ExportServices, PurchaseManager,
          ReminderService, SeedDataService, JurisdictionCatalog, AppSession
```

**Communication:** SwiftData queries + shared `AppSession` / `PurchaseManager` via SwiftUI `environment`.

---

## IFTA math (MVP)

```
fleetMPG = totalMiles / totalGallons   (nil if gallons == 0)
taxableGallons_j = miles_j / fleetMPG  (0 if no MPG)
netTaxable_j = taxableGallons_j − gallonsPurchased_j
tax_j = netTaxable_j × (rate + surcharge)
netTax = Σ tax_j
```

Seed rates are **illustrative placeholders**, labeled in UI. Users must edit/verify before filing.

---

## Localization (EN + TR)

- String Catalog: `IFTALedger/Resources/Localizable.xcstrings`  
- Settings → Language: System / English / Turkish  
- Jurisdiction display names include TR labels  
- PDF disclaimer switches by language  

---

## Product IDs

| Key | Value |
|-----|--------|
| Bundle ID | `com.iftledger.app` |
| IAP | `com.iftledger.app.unlock` |
| Version | 1.0.0 (1) |

Create matching IAP in App Store Connect before production purchase testing (sandbox works with StoreKit config locally).

---

## Phase 0 → Phase 1 deltas

- Turkish added (Phase 0 said English-only; user requested TR in Phase 1)  
- GPS **not** implemented (manual-first; deferred)  
- Reefer / exempt miles **not** implemented  
- Receipt photos **not** implemented  

---

## Next phase

**Phase 2 — UX Polish & QA** when user says: `Continue to Phase 2`
