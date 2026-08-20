# Final UI Notes — Phase 2

**App:** IFTA Ledger  
**Date:** 2026-08-20  
**Audience:** Design / ASO screenshot planning / Phase 3–4 marketing

---

## Visual system

| Token | Choice |
|-------|--------|
| Accent | Green system AccentColor (light + darker dark-mode variant) |
| Surfaces | System background + `.thinMaterial` cards |
| Corner radius | 14pt continuous on primary controls/cards |
| Primary CTA height | 56–64pt |
| List row comfort | Extra vertical padding (~10pt) |
| Typography | SF Pro / system; titles bold; numbers `.monospacedDigit()` where useful |
| Color mode | Follows system Light/Dark (no forced dark) |

Avoided: purple gradients, cream/serif “AI default” looks, glow, pill spam.

---

## Information architecture (locked)

1. **Home** — quarter pulse, deadline countdown, stats, Log Miles / Log Fuel  
2. **Miles** — quarter filter + mileage list  
3. **Fuel** — quarter filter + fuel list  
4. **Report** — summary, per-jurisdiction rows, PDF/CSV exports  
5. **More** — unlock/restore, language, reminders, vehicle, rates, legal  

Core cab path: **Home → Log Fuel/Miles → Report → Export** in few taps.

---

## Phase 2 UX polish shipped

1. **Validation banners** when miles/gallons invalid (no silent fail)  
2. **Searchable jurisdiction picker** (code + EN/TR name)  
3. **Larger list rows** and save bars with light haptic on success  
4. **Home deadline subtitle** (days remaining / passed)  
5. **Report export expansion** — PDF, summary CSV, detail CSV bundle  
6. **Export disabled** when quarter empty  
7. **Rates search** + **reset to seed** confirmation  
8. **Locale applied at RootView** so onboarding/paywall/follow language  
9. **Unit #** and remaining chrome strings localized EN/TR  
10. **Offline note** in About  

---

## Screenshot-ready screens (for Phase 4)

Use dark mode + sample data (TX/OK/CA miles + fuel) for truck-stop realism.

| # | Shot concept | Screen |
|---|--------------|--------|
| 1 | Quarterly IFTA Without Spreadsheets | Home (stats + deadline + CTAs) |
| 2 | Log Miles by State | Miles list or Add Miles sheet |
| 3 | Track Fuel by Jurisdiction | Fuel list or Add Fuel sheet |
| 4 | Filing-Ready Quarterly Reports | Report with jurisdiction rows |
| 5 | Offline. No Account. | More → About / offline note |
| 6 | One Payment. No Subscription. | Paywall |

Keep copy on device chrome short; marketing overlays carry the headlines.

---

## Accessibility / cab notes

- Minimum interactive height targeted at **44–56pt+**  
- Combined accessibility on stat cards and report rows  
- Dynamic Type: system fonts; XXL not fully reflow-tested — recheck in Phase 9  
- Decimal pads for numeric entry; comma→dot parsing for TR/EU keyboards  

---

## Language

| Code | Coverage |
|------|----------|
| `en` | Full UI catalog |
| `tr` | Full UI catalog + jurisdiction names |
| In-app | System / English / Turkish |

PDF disclaimer switches with effective language.

---

## Do not regress

- Legal wording: filing-ready / verify rates — never “IFTA compliant”  
- Manual-first logging (no GPS required)  
- One-time unlock only (no subscription UI)  
- Rates always editable and labeled as seed/verify  

---

## Next

**Phase 3 — App Store Metadata & ASO** when user says: `Continue to Phase 3`
