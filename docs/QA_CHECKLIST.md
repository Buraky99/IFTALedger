# QA Checklist — Phase 2

**App:** IFTA Ledger  
**Updated:** 2026-08-20 (honesty pass before Phase 3)  
**Build:** Debug / iOS 17+  
**Automated:** `IFTALedgerTests` — **5/5 passed** (iPhone 17 Simulator, iOS 26.2)

---

## What was actually tested (honest)

| Layer | Tested? | Evidence |
|-------|---------|----------|
| Compile / link | **Yes** | `xcodebuild` → **BUILD SUCCEEDED** |
| IFTA math (MPG, taxable, net tax, credits) | **Yes** | XCTest + Swift smoke (`SMOKE_OK`) |
| Quarter date filtering | **Yes** | XCTest |
| Filing deadline calendar math | **Yes** | XCTest |
| CSV summary generation | **Yes** | XCTest |
| Full UI tap-through on Simulator UI | **No** | Interactive `simctl` blocked in this agent environment; do in Xcode before Phase 9 |
| Airplane Mode / Share Sheet / StoreKit device | **No** | Manual |

**Verdict:** Core calculator + build are solid → proceed with Phase 3 metadata. Full store-ready UI QA remains for Phase 9 (human in Xcode).

---

## How to verify (human)

1. Open `IFTALedger.xcodeproj` → Run  
2. Onboarding → paywall → **Debug Unlock**  
3. Airplane Mode → log miles/fuel → Report → PDF/CSV  
4. `⌘U` or:  
   `xcodebuild test -scheme IFTALedger -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'`

---

## Automated results

| Test | Result |
|------|--------|
| Fleet MPG + taxable allocation + net tax | Pass |
| Quarter date filtering | Pass |
| Zero gallons → nil MPG | Pass |
| Filing deadlines Q1–Q4 | Pass |
| CSV summary headers | Pass |

---

## Manual checklist (Phase 9)

### Offline / storage
- [ ] Airplane Mode → add miles + fuel → Report updates  
- [ ] Kill app → relaunch → data persists  
- [ ] No login prompts  

### Quarter / rates / export
- [ ] Quarter picker filters lists + report  
- [ ] Edit rate → tax updates; reset seed works  
- [ ] PDF + CSV + detail CSVs via Share Sheet  
- [ ] Empty quarter disables export  

### UX / commerce
- [ ] Dark Mode + EN/TR language  
- [ ] StoreKit unlock + Restore  
- [ ] Reminders permission + schedule  

### Legal
- [x] No “IFTA compliant” claims in strings  
- [x] Filing-ready / verify-rates wording present  

---

## Sign-off

| Area | Status |
|------|--------|
| Build | Succeeded |
| Unit tests | 5/5 Passed |
| Manual UI QA | Pending human (Phase 9) |
