# Product Decisions — Phase 0

**App:** IFTA Ledger  
**Platform:** iOS (SwiftUI), offline-first  
**Phase:** 0 — Research & Product Decisions  
**Status:** Locked for MVP unless Phase 1 uncovers a hard technical constraint

---

## 1. Positioning

| Field | Decision |
|-------|----------|
| One-liner | Quarterly IFTA filing without spreadsheets or subscriptions. |
| Category | Productivity / Finance (confirm App Store Connect primary category: Finance or Business) |
| Audience | Owner-operators, independent truck drivers, small operators filing IFTA manually |
| Not for (MVP) | Multi-driver SaaS fleets, ELD/telematics shops, live tax e-file |

**Differentiation (must remain true in copy and product)**
1. One-time purchase — **no subscription in MVP** (including no “rate update” sub)  
2. Offline-first — no account, no required cloud  
3. IFTA-specialist — trip miles + fuel + quarterly summary, not dispatch/profit suite  
4. Honest rates — user-editable table; user verifies before filing  

---

## 2. Monetization

| Item | Decision |
|------|----------|
| Price | **$14.99** one-time (StoreKit 2 non-consumable) |
| Trial | **One free try: 24 hours wall-clock** from “Try Free”. Stored in UserDefaults (not SwiftData). Expires even if app stays open. Then hard paywall (Buy Once only). |
| Subscriptions | **None in MVP** |
| Rate updates | **Manual / user-edited.** Ship with a seed table (public IFTA-style rates for a labeled quarter). In-app banner: “Rates are editable. Verify before filing.” |
| Refunds / support | Standard App Store; support URL TBD — placeholders in `docs/APP_STORE_METADATA.md` (Phase 3) |

**Rationale:** SwIFTA Sheet already owns “$14.99 + optional rate sub.” Pure one-time is a cleaner anti-subscription story vs FleetCollect/HaulLog and undercuts HaulWise Pro ($19.99) while staying specialist.

---

## 3. Legal & trust wording (non-negotiable)

| Allowed | Forbidden |
|---------|-----------|
| IFTA-ready reports | IFTA compliant |
| Filing-ready export / summary | Guaranteed filing accuracy |
| Tax calculator / record-keeping tool | We submit your return / official IFTA partner |
| Verify rates with your base jurisdiction | Audit-proof / audit-ready *(prefer “organized for your records”)* |

Every export PDF footer and Settings → About must include a short disclaimer.

---

## 4. Platform & tech stack

| Layer | Choice | Notes |
|-------|--------|-------|
| UI | SwiftUI | Large tap targets; system Dynamic Type where practical |
| Persistence | **SwiftData** (preferred) or Core Data if needed | Local only; 4+ year retention |
| Location | CoreLocation **optional / Phase 1 stretch** | Manual miles are MVP-critical |
| Export | PDFKit + CSV writer | Share sheet |
| Purchases | StoreKit 2 | Non-consumable `iftledger.pro` (name TBD) |
| Backend | **None** | No auth, no sync server |

**Dark mode:** First-class. Cab / night driving assumed.

**Localization MVP:** English + Turkish (Phase 1 user request). Device language / in-app language picker.

---

## 5. Information architecture (MVP)

Primary tabs (working):

1. **Home / Quarter** — current quarter pulse, deadlines, net summary teaser  
2. **Miles** — jurisdiction mileage log (manual)  
3. **Fuel** — fuel purchases by jurisdiction  
4. **Report** — quarterly IFTA summary + export  
5. **More** — rates, settings, purchase restore, about/legal  

**Driver UX rules**
- Primary actions reachable in ≤2 taps from tab root  
- Minimum comfortable tap height ~44–56 pt; prefer oversized primary buttons  
- Numeric entry optimized (decimal pad, quick jurisdiction picker)  
- Works with gloves / one-handed where reasonable  

---

## 6. Core calculation model (MVP)

Per selected quarter + vehicle (single vehicle MVP):

1. Sum **miles** by jurisdiction  
2. Sum **fuel gallons purchased** by jurisdiction (taxable fuel types; start with diesel; optional gasoline)  
3. Compute **fleet MPG** = total miles / total gallons (define handling when gallons = 0)  
4. Per jurisdiction: **taxable gallons** ≈ miles_j / MPG (standard IFTA-style allocation)  
5. **Net taxable gallons** = taxable gallons − gallons purchased in jurisdiction  
6. **Tax / credit** = net taxable gallons × jurisdiction rate (and optional surcharge field if we include it)  

Exact formulas and edge cases (exempt miles, reefer fuel) documented in Phase 1 `BUILD_NOTES.md`. MVP may defer reefer / exempt miles if timeboxed — see `MVP_SCOPE.md`.

---

## 7. Tax rate maintenance (critical product decision)

**Problem:** Official IFTA rates change quarterly. Without a server or subscription, we cannot promise always-current rates.

**Decision**
- Ship **editable rate table** for all IFTA jurisdictions (US contiguous + Canadian provinces as applicable)  
- Seed data labeled with **rate quarter / effective period** in UI  
- In-app reminder each new quarter: “Update rates before filing”  
- Document update process for the developer in this file (below)  
- Marketing must never claim “always current official rates” without a verified update pipeline  

**Developer maintenance process**
1. Each IFTA quarter, download official matrix from https://www.iftach.org/taxmatrix4/  
2. Convert diesel rates into `rate-packs/current.json` (bump `id`, e.g. `2026-Q3-v1`, update `label`)  
3. Copy the same file to `IFTALedger/Resources/RatePacks/current.json` and ship an app update **and/or** host at the GitHub raw URL in `RateUpdateService.remoteURL`  
4. In app: **More → Tax Rates → Update Rates**  
   - Same `id` → “Already up to date”  
   - Newer `id` → confirm **Update all** or **Keep my edits**  
5. New calendar quarter → Home soft prompt once  

Users who edited a jurisdiction are tagged; preserve mode skips those codes.
---

## 8. Reminders

- Local notifications for filing deadlines:  
  - Q1 → Apr 30  
  - Q2 → Jul 31  
  - Q3 → Oct 31  
  - Q4 → Jan 31  
- Reminder offsets (MVP): 14 days and 3 days before deadline (user-togglable)  
- No push server  

---

## 9. Data retention & backup

- Keep at least **4 years** of quarters on device (IFTA recordkeeping norm)  
- No forced purge  
- Backup: device backups / optional user export; **no required iCloud sync** in MVP (optional iCloud later is a product decision, off by default)  

---

## 10. GPS (decision)

| Scope | Decision |
|-------|----------|
| MVP | **Manual mileage entry** is required and complete without GPS |
| Optional | GPS state-line tracking = **Phase 1 stretch** or Phase 2+ if time allows |
| Default | GPS off; explicit opt-in; clear battery/permission copy |

---

## 11. Success metrics (post-launch, qualitative)

- Driver can log a fuel stop in under 30 seconds  
- Driver can produce PDF + CSV for a quarter without leaving the app’s share sheet  
- App Store messaging consistently beats “subscription IFTA tracker” on price honesty  

---

## 12. Open decisions deferred past Phase 0

| Topic | Deferred to |
|-------|-------------|
| Exact IAP product ID & paywall placement | Phase 1 |
| Receipt photo attach | Phase 2+ (nice-to-have) |
| Multi-vehicle | Post-MVP |
| Spanish localization | Post-MVP |
| Rate CSV import from IFTA matrix | Post-MVP |
| Optional iCloud backup toggle | Post-MVP |

---

## Decision log

| Date | Decision | Owner |
|------|----------|-------|
| 2026-08-20 | Name: **IFTA Ledger**; folder `IFTALedger` | Phase 0 |
| 2026-08-20 | Price $14.99 one-time; no subscription MVP | Phase 0 |
| 2026-08-20 | SwiftUI + SwiftData + StoreKit 2 + PDFKit | Phase 0 |
| 2026-08-20 | Manual-first; GPS optional/stretch | Phase 0 |
| 2026-08-20 | Editable rates; no rate subscription | Phase 0 |
