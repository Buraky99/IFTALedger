# Known Limitations — Phase 1

**App:** IFTA Ledger  
**Date:** 2026-08-20

Honest list of what this MVP does **not** do yet, and caveats operators should know.

---

## Tax & compliance

1. **Seed rates are not official IFTA rates.** They are deterministic placeholders so calculations work offline. Always edit/verify against your base jurisdiction before filing.  
2. **No “IFTA compliant” claim.** Exports are **filing-ready summaries** for your records only.  
3. **No e-file.** The app does not submit returns to any jurisdiction.  
4. **Simplified fuel model.** Diesel + gasoline only. No dedicated reefer / LNG / CNG / propane separation.  
5. **No exempt / non-IFTA miles** field yet. All logged miles enter the MPG pool.  
6. **Surcharge** is a single editable field per jurisdiction — jurisdiction-specific surcharge rules may be more complex.  
7. **Currency** is USD-formatted in UI/PDF; Canadian amounts are not localized as CAD.

---

## Tracking & fleet

8. **No GPS / state-line auto miles** in this build (manual entry only).  
9. **Single vehicle** profile only — not multi-truck / multi-driver.  
10. **No ELD / telematics** integration.  
11. **No receipt photo** capture or OCR.

---

## Data & sync

12. **On-device only.** No account, no cloud sync, no multi-device merge. Device loss without a backup risks data loss (use device backup / export CSV).  
13. **4-year retention** is by storage policy (no auto-delete) — not a separate archive UI.  
14. **CSV export** includes jurisdiction **summary**, plus optional **detail bundle** (summary + miles + fuel).

---

## Purchases

15. Production IAP requires App Store Connect product `com.iftledger.app.unlock` and a signing Team.  
16. **Debug Unlock** appears only in DEBUG builds.  
17. Offline use works after unlock; **purchase/restore needs network**.

---

## Localization & UX

18. **EN + TR** UI strings are covered; some secondary labels (e.g. “Unit #”) remain English.  
19. App icon is a placeholder asset slot — replace before App Store submission.  
20. Landscape iPhone is not optimized (portrait primary).  
21. Dynamic Type is partially supported via system fonts; not fully stress-tested at accessibility XXL sizes.

---

## Platform

22. **iOS 17+** required.  
23. iPad runs (universal target) but layouts are iPhone-first.  
24. No widgets, Apple Watch, or Mac Catalyst focus.

---

## Planned for later phases (not bugs)

| Item | Target |
|------|--------|
| UX polish + QA checklist | Phase 2 |
| App Store metadata / ASO | Phase 3 |
| Screenshot package | Phase 4 |
| Optional GPS | Post-MVP / stretch |
| Official rate import helper | Post-MVP |
| App icon & marketing visuals | Phase 4+ |
