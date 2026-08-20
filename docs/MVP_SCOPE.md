# MVP Scope — Phase 0

**App:** IFTA Ledger  
**Goal:** Ship a production-quality, offline, one-time-purchase IFTA calculator + trip/fuel log for owner-operators.  
**Out of scope philosophy:** If it is not needed to log miles, log fuel, compute a quarter, or export filing-ready files, it waits.

---

## In scope (MVP)

### Logging
- [ ] Manual **jurisdiction mileage** entries (date, jurisdiction, miles; optional notes / odometer fields)
- [ ] Manual **fuel purchase** entries (date, jurisdiction, gallons, total $ or $/gal, fuel type starting with diesel)
- [ ] Fast jurisdiction picker (US IFTA states + Canadian provinces as supported set)
- [ ] Edit / delete entries
- [ ] Quarter filter on lists (Q1–Q4 + year)

### Calculation & rates
- [ ] Quarter selector (year + Q1–Q4)
- [ ] Fleet MPG for selected quarter
- [ ] Per-jurisdiction: miles, gallons purchased, taxable gallons, net taxable gallons, tax owed / credit
- [ ] Editable **tax rate table** (rate + optional surcharge field if included)
- [ ] Seed rates with visible “Rates as of / for quarter” label
- [ ] Single vehicle profile (name/unit # optional)

### Reports & export
- [ ] Quarterly summary screen (human-readable)
- [ ] **PDF** export (filing-ready summary + disclaimer footer)
- [ ] **CSV** export (miles, fuel, and/or jurisdiction summary — define columns in Phase 1)
- [ ] System share sheet

### Compliance helpers (lightweight)
- [ ] Filing deadline display for current/next quarter
- [ ] Local notification reminders (opt-in)
- [ ] On-device retention suitable for **4+ years** of quarters (no auto-delete)

### Commerce & app shell
- [ ] StoreKit 2 one-time unlock ($14.99)
- [ ] Restore Purchases
- [ ] Onboarding (3–5 screens): value prop, how logging works, rate honesty, paywall
- [ ] Settings: reminders, appearance, about, legal disclaimer, data export all
- [ ] Dark mode support
- [ ] Large primary tap targets / driver-friendly forms

### Platform constraints
- [ ] Offline-capable for all core flows after install / purchase restore
- [ ] No account / no required network (IAP restore may need network)

---

## Stretch (Phase 1 only if schedule allows)

- [ ] Optional GPS state-line mileage assist (opt-in, off by default)
- [ ] Exempt / non-IFTA miles field
- [ ] Reefer / non-taxable fuel separation
- [ ] Gasoline + alternate fuel types beyond diesel
- [ ] Free browse mode vs hard paywall A/B (engineering toggle)

---

## Explicitly out of MVP

| Item | Why excluded |
|------|----------------|
| Backend sync / multi-device cloud | Offline-first promise |
| Accounts / login | Privacy + scope |
| Subscriptions / rate-update IAP | Positioning |
| Live e-file to jurisdictions | Legal + integration scope |
| Full fleet dispatch / ELD | Different product |
| Multi-driver / multi-truck SaaS | Solo focus |
| Load board / profit go-no-go (HaulWise lane) | Stay IFTA-specialist |
| DVIR / maintenance / Schedule C expenses (RIGLOG lane) | Scope |
| Receipt OCR | Accuracy risk + time |
| Android | iOS first |
| Spanish UI | Out of MVP (EN+TR shipped in Phase 1 instead) |
| “IFTA compliant” claims | Legal |

---

## Acceptance criteria (MVP done)

1. User can unlock with one-time IAP (sandbox-tested).  
2. User can enter miles and fuel for a quarter across multiple jurisdictions without network.  
3. Report screen matches summed logs and rate table math for a fixture dataset.  
4. User can export PDF and CSV and open them via Share Sheet.  
5. User can edit a jurisdiction rate and see tax figures update.  
6. Deadline UI shows correct next filing date for the selected quarter.  
7. App copy uses only approved legal wording.  
8. Dark mode usable; primary buttons large enough for cab use.  

---

## Phase handoff

| Next phase | Deliverable |
|------------|-------------|
| Phase 1 | Full SwiftUI app + `docs/BUILD_NOTES.md` + `docs/KNOWN_LIMITATIONS.md` |
| Phase 2 | QA polish + `docs/QA_CHECKLIST.md` + `docs/FINAL_UI_NOTES.md` |

**Do not start Phase 1 until user says:** `Continue to Phase 1`
