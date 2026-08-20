# Rate packs

`current.json` is what the app downloads (GitHub raw) and ships as offline fallback.

## Can users update without an App Store release?

**Yes** — host `rate-packs/current.json` at the URL in `RateUpdateService.remoteURL`, then users tap **Update Rates**.  
No App Store binary update required. The copy inside the IPA is only a fallback when remote/network fails.

## Automate from official IFTA matrix

```bash
python3 scripts/fetch_ifta_rates.py              # latest published quarter
python3 scripts/fetch_ifta_rates.py --quarter 2Q2026
```

Downloads `https://www.iftach.org/taxmatrix/charts/{quarter}.xml`, extracts **Special Diesel** rates in the **US$** column, writes:

- `rate-packs/current.json`
- `IFTALedger/Resources/RatePacks/current.json`

Then **git commit + push**. App users pull the new pack on next Update Rates.

CI automation: `.github/workflows/update-ifta-rates.yml` (weekly + manual).

## Notes

- Keep “verify before filing” (some jurisdictions have footnote/surcharge rules).
- `id` bumps only when content changes (`contentHash`).
