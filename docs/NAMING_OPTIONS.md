# Naming Options — Phase 0

**Decision date:** 2026-08-20  
**Chosen product name:** **IFTA Ledger**  
**Chosen folder / Xcode project:** `IFTALedger`  
**Suggested App Store display name:** IFTA Ledger  
**Suggested subtitle (≤30 chars):** Trip Log & Fuel Tax

---

## Selection criteria

| Criterion | Weight | Notes |
|-----------|--------|--------|
| ASO / keyword density | High | Prefer “IFTA” in the primary name |
| Trademark / collision risk | High | Avoid near-clones of SwIFTA Sheet, HaulWise, RIGLOG, HaulLog, FleetCollect |
| Owner-operator clarity | High | Name should signal records + filing, not fleet SaaS |
| Pronounceability | Medium | Easy to say at a truck stop |
| Longevity | Medium | Works if we later add optional GPS or multi-vehicle |

---

## Shortlist

| Option | Pros | Cons | Score |
|--------|------|------|-------|
| **IFTA Ledger** | Strong ASO; “ledger” = records & filing; professional; distant from competitors | Slightly formal; not playful | **9.2** |
| SoloIFTA | Clear owner-op positioning; short | Weaker “tool” cue; may read as niche brand only | 8.1 |
| QuarterIFTA | Filing cadence in brand | Narrow; sounds seasonal-only | 7.0 |
| MileFuel IFTA | Describes MVP logs | Clunky; hard to say | 6.4 |
| CabTax Log | Cab metaphor, memorable | Weak ASO without IFTA in primary | 6.0 |
| IFTASheet / IFTA Sheet | Matches brief suggestion | High collision with **SwIFTA Sheet**; poor differentiation | **Reject** |
| StateLine IFTA | GPS/jurisdiction vibe | Over-promises GPS if MVP is manual-first | 6.8 |
| OwnerOp IFTA | Audience in name | Awkward capitalization; less tool-like | 7.2 |

---

## Rejected / collision notes

- **IFTASheet / SwIFTA-like names:** Direct competitor brand territory; App Store confusion risk.
- **Haul\*** family: Crowded by HaulWise and HaulLog.
- **RIG\***: Occupied by RIGLOG expense suite.
- **Fleet\***: Implies multi-driver SaaS (FleetCollect lane).

---

## Final brand kit (working)

| Element | Value |
|---------|--------|
| Product name | IFTA Ledger |
| One-line | Quarterly IFTA filing without spreadsheets or subscriptions. |
| Bundle ID (proposed) | `com.iftledger.app` *(confirm before App Store Connect)* |
| Legal disclaimer tone | “IFTA-ready reports” / “filing-ready export” — never “IFTA compliant” or guaranteed accuracy |

---

## Next naming checks (Phase 3 / 8)

- [ ] App Store Connect name availability
- [ ] Trademark quick search (US / Canada)
- [ ] Domain / social handle availability (optional; not required for MVP)
