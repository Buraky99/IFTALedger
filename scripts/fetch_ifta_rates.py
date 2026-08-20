#!/usr/bin/env python3
"""
Fetch official IFTA Tax Rate Matrix XML and build rate-packs/current.json
for IFTA Ledger (Special Diesel, US$ column).

Usage:
  python3 scripts/fetch_ifta_rates.py              # auto latest available quarter
  python3 scripts/fetch_ifta_rates.py --quarter 2Q2026
  python3 scripts/fetch_ifta_rates.py --dry-run

Then commit + push so the app's remote URL serves the new pack.
Users tap Update Rates — no App Store release required.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
import urllib.error
import urllib.request
from datetime import datetime, timezone
from pathlib import Path
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
OUT_REPO = ROOT / "rate-packs" / "current.json"
OUT_BUNDLE = ROOT / "IFTALedger" / "Resources" / "RatePacks" / "current.json"
BASE = "https://www.iftach.org/taxmatrix/charts"

# Codes the app ships (skip AK/HI / others not in catalog if present)
APP_CODES = {
    "AL", "AR", "AZ", "CA", "CO", "CT", "DE", "FL", "GA", "IA", "ID", "IL", "IN", "KS",
    "KY", "LA", "MA", "MD", "ME", "MI", "MN", "MO", "MS", "MT", "NC", "ND", "NE", "NH",
    "NJ", "NM", "NV", "NY", "OH", "OK", "OR", "PA", "RI", "SC", "SD", "TN", "TX", "UT",
    "VA", "VT", "WA", "WI", "WV", "WY",
    "AB", "BC", "MB", "NB", "NL", "NS", "ON", "PE", "QC", "SK",
}


def quarter_candidates(now: datetime | None = None) -> list[str]:
    now = now or datetime.now(timezone.utc)
    y, m = now.year, now.month
    q = (m - 1) // 3 + 1
    out: list[str] = []
    yy, qq = y, q
    for _ in range(6):
        out.append(f"{qq}Q{yy}")
        # IFTA file naming is like 2Q2026
        out[-1] = f"{qq}Q{yy}"
        qq -= 1
        if qq == 0:
            qq = 4
            yy -= 1
    # Fix format: should be 2Q2026 not from broken - rebuild cleanly
    out = []
    yy, qq = y, q
    for _ in range(6):
        out.append(f"{qq}Q{yy}")
        qq -= 1
        if qq == 0:
            qq = 4
            yy -= 1
    return out


def download(url: str) -> bytes:
    req = urllib.request.Request(url, headers={"User-Agent": "IFTALedger-rate-bot/1.0"})
    with urllib.request.urlopen(req, timeout=60) as resp:
        return resp.read()


def find_latest_quarter(explicit: str | None) -> str:
    if explicit:
        return explicit
    for q in quarter_candidates():
        url = f"{BASE}/{q}.xml"
        try:
            data = download(url)
            if data.lstrip().startswith(b"<?xml") or b"<FILE>" in data[:500]:
                print(f"Using quarter file: {q}")
                return q
        except urllib.error.HTTPError as e:
            print(f"skip {q}: HTTP {e.code}")
        except Exception as e:
            print(f"skip {q}: {e}")
    raise SystemExit("No IFTA matrix XML found for recent quarters")


def parse_special_diesel_us(xml_bytes: bytes) -> tuple[str, list[dict]]:
    # Strip DOCTYPE for ElementTree friendliness
    text = xml_bytes.decode("latin-1", errors="ignore")
    text = re.sub(r"<!DOCTYPE.*?\].*?>", "", text, flags=re.S)
    root = ET.fromstring(text)
    quarter = (root.findtext("QUARTER") or "").strip()
    rates: list[dict] = []

    for record in root.findall("RECORD"):
        jur = record.find("JURISDICTION")
        if jur is None or not (jur.text or "").strip():
            continue
        code = jur.text.strip().upper()
        if code not in APP_CODES:
            continue

        # Walk FUEL_TYPE / RATE pairs in document order
        diesel_us = None
        children = list(record)
        i = 0
        while i < len(children):
            node = children[i]
            if node.tag == "FUEL_TYPE" and (node.text or "").strip() == "Special Diesel":
                # next RATE elements until next FUEL_TYPE
                j = i + 1
                while j < len(children) and children[j].tag == "RATE":
                    rate_node = children[j]
                    if rate_node.attrib.get("COUNTRY") == "US":
                        raw = (rate_node.text or "0").strip()
                        try:
                            diesel_us = float(raw)
                        except ValueError:
                            diesel_us = 0.0
                    j += 1
                i = j
                continue
            i += 1

        if diesel_us is None:
            continue

        rates.append(
            {
                "code": code,
                "ratePerGallon": round(diesel_us, 4),
                "surchargePerGallon": 0.0,
            }
        )

    rates.sort(key=lambda r: r["code"])
    # Some jurisdictions appear twice (footnote/surcharge rows) — keep last US diesel rate.
    dedup: dict[str, dict] = {}
    for row in rates:
        dedup[row["code"]] = row
    rates = sorted(dedup.values(), key=lambda r: r["code"])
    return quarter, rates


def quarter_label(ifta_quarter: str) -> tuple[str, str]:
    """2Q2026 -> ('2026-Q2', 'Q2 2026')"""
    m = re.fullmatch(r"([1-4])Q(\d{4})", ifta_quarter.strip())
    if not m:
        # try QUARTER text variants
        m2 = re.search(r"([1-4])Q(\d{4})", ifta_quarter)
        if not m2:
            raise ValueError(f"Unrecognized quarter: {ifta_quarter}")
        m = m2
    q, y = m.group(1), m.group(2)
    return f"{y}-Q{q}", f"Q{q} {y}"


def build_pack(ifta_quarter: str, rates: list[dict], previous: dict | None) -> dict:
    q_key, q_pretty = quarter_label(ifta_quarter)
    payload_for_hash = json.dumps(rates, sort_keys=True, separators=(",", ":"))
    digest = hashlib.sha256(payload_for_hash.encode()).hexdigest()[:8]

    version = 1
    if previous and previous.get("quarter") == q_key:
        prev_id = previous.get("id", "")
        m = re.search(r"-v(\d+)$", prev_id)
        if m and previous.get("contentHash") == digest:
            # unchanged
            return previous
        if m:
            version = int(m.group(1)) + 1

    now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    return {
        "id": f"{q_key}-v{version}",
        "quarter": q_key,
        "label": f"{q_pretty} IFTA Special Diesel (US$) — verify before filing",
        "source": f"Official IFTA matrix XML {ifta_quarter} via iftach.org",
        "publishedAt": now,
        "contentHash": digest,
        "disclaimer": (
            "Derived from the public IFTA Tax Rate Matrix (Special Diesel, US$ column). "
            "Not an official filing. Some jurisdictions have footnote/surcharge rules — "
            "verify with your base jurisdiction before filing."
        ),
        "rates": rates,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--quarter", help="e.g. 2Q2026")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    qfile = find_latest_quarter(args.quarter)
    xml_bytes = download(f"{BASE}/{qfile}.xml")
    quarter_text, rates = parse_special_diesel_us(xml_bytes)
    if not rates:
        print("ERROR: no diesel rates parsed", file=sys.stderr)
        return 1

    used_quarter = quarter_text or qfile
    previous = None
    if OUT_REPO.exists():
        previous = json.loads(OUT_REPO.read_text())

    pack = build_pack(used_quarter, rates, previous)
    if previous and pack.get("id") == previous.get("id") and pack.get("contentHash") == previous.get("contentHash"):
        print(f"No rate changes vs existing pack {pack['id']} ({len(rates)} jurisdictions)")
        return 0

    text = json.dumps(pack, indent=2) + "\n"
    print(f"Built {pack['id']} with {len(rates)} jurisdictions")
    if args.dry_run:
        print(text[:500], "...")
        return 0

    OUT_REPO.parent.mkdir(parents=True, exist_ok=True)
    OUT_BUNDLE.parent.mkdir(parents=True, exist_ok=True)
    OUT_REPO.write_text(text)
    OUT_BUNDLE.write_text(text)
    print(f"Wrote {OUT_REPO}")
    print(f"Wrote {OUT_BUNDLE}")
    print("Next: git commit + push. App users pull via Update Rates (no App Store update).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
