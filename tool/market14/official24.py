"""Stage 24. Offline candidate built only from the pinned public archive.
No personal ledger, no network, no change to the historical J/K pins.
"""
from collections import Counter, defaultdict
from datetime import date
from pathlib import Path
from zipfile import ZipFile
import json
import re

from coverage_fii import audit
from isin14 import verify
from pipeline import digest, encode, write


def pinned(base, suffix):
    key = (base / f"release14{suffix}.txt").read_text().strip()
    if not re.fullmatch("[a-f0-9]{64}", key):
        raise ValueError("invalid pin")
    raw = (base / (key + ".json")).read_bytes()
    if digest(raw) != key:
        raise ValueError("changed release")
    return key, json.loads(raw)


def market(base, symbols, through):
    spots, identities, files = {}, defaultdict(set), {}
    for year in range(2020, int(through[:4]) + 1):
        path = base / f"{year}.data"
        files[str(year)] = digest(path.read_bytes())
        with ZipFile(path) as archive, archive.open(f"COTAHIST_A{year}.TXT") as records:
            for line in records:
                if line[:2] != b"01" or line[24:27] != b"010":
                    continue
                symbol = line[12:24].decode("latin1").strip()
                if symbol not in symbols:
                    continue
                day = line[2:10].decode()
                if day > through.replace("-", ""):
                    continue
                key = symbol, day[:4] + "-" + day[4:6]
                isin = line[230:242].decode().strip()
                identities[symbol, day].add(isin)
                row = day, isin, int(line[108:121]), int(line[210:217])
                if key in spots and spots[key][0] == day and row != spots[key]:
                    raise ValueError("conflicting close")
                if key not in spots or day > spots[key][0]:
                    spots[key] = row
    return spots, identities, files


def eligible(rows, isin, identities, observations):
    for row in rows:
        record, pay = date.fromisoformat(row["Record"]), date.fromisoformat(row["Pay"])
        if record > pay or not 0 < row["Rate"] < float("inf"):
            return False
        symbol = row["Ticker"]
        spot = identities.get((symbol, record.strftime("%Y%m%d")))
        if spot and spot != {isin}:
            return False
        if row["Source"] == "fundosnet":
            # A fund may pay on units issued before its first exchange trade.
            # A unique dated issuer + ISIN in the active filing is sufficient.
            registry = observations.get((symbol, row["Record"]), [])
            if len(registry) != 1 or not registry[0][0] or registry[0][1] != isin:
                return False
        elif not spot:
            return False
    return True


def run(root):
    base = root / "market14"
    g, events = pinned(base, "g")
    h, archive = pinned(base, "h")
    j, prior = pinned(base, "j")
    k, equity = pinned(base, "k")
    through = archive["through"]
    if archive["parent"] != g or prior["parent"] != h or equity["parent"] != j:
        raise ValueError("release chain")
    proof = audit(base, root / "official14", through, version="g", save=False)
    if proof["review"] or proof["omitted"] or proof["version"] != g:
        raise ValueError("document revision")
    hashes = set()
    for folder in (base, base / "avisos", base / "fatos", base / "novos"):
        for path in folder.iterdir():
            if path.is_file() and path.stat().st_size < 12000000:
                hashes.add(digest(path.read_bytes()))
    groups = defaultdict(list)
    if len({e["Id"] for e in events}) != len(events):
        raise ValueError("duplicate event")
    for e in events:
        if not "2020-01" <= e["Pay"][:7] < through[:7]:
            continue
        if e["Source"] not in ("fundosnet", "ri", "ri-bancos", "cvm-ipe"):
            raise ValueError("unapproved provenance")
        if e["Source"] == "fundosnet":
            if e["Id"] != "report-429650-p5":
                if not re.fullmatch("fnet-[0-9]+", e["Id"]) or not verify(
                        (base / "fnet14" / (e["Id"][5:] + ".xml")).read_bytes(), e):
                    raise ValueError("event mismatch")
        elif e["Hash"] not in hashes or ("RecordHash" in e and e["RecordHash"] not in hashes):
            raise ValueError("missing source document")
        groups[e["Ticker"], e["Pay"][:7]].append(e)

    spots, identities, files = market(base, {s for s, _ in groups}, through)
    observations = defaultdict(list)
    for o in archive["observations"]:
        observations[o["symbol"], o["day"]].extend(o["identities"])
    funds, stocks, reasons = [], [], Counter()
    blocked = set(archive["blocked"])
    for (symbol, month), rows in sorted(groups.items()):
        fund = rows[0]["Source"] == "fundosnet"
        if any((e["Source"] == "fundosnet") != fund for e in rows):
            raise ValueError("mixed instrument")
        spot = spots.get((symbol, month))
        if not spot or len(spot[1]) != 12 or spot[2] <= 0 or spot[3] != 1:
            reasons["close"] += 1
            continue
        day, isin, cents, _ = spot
        if isin + "/" + month in blocked or any(e.get("Isin", isin) != isin for e in rows):
            reasons["blocked_or_changed"] += 1
            continue
        if not eligible(rows, isin, identities, observations):
            reasons["record_identity"] += 1
            continue
        items = []
        for e in rows:
            item = dict(record=e["Record"], pay=e["Pay"], rate=e["Rate"], id=e["Id"])
            if not fund:
                item["kind"] = "JCP" if e["Jcp"] else "Dividendo"
            items.append(item)
        (funds if fund else stocks).append(dict(symbol=symbol, month=month, isin=isin,
            closeDay=day, close=cents / 100, events=items))
    # International estimates retain their original status. No promotion to official coverage.
    first = encode(dict(parent=h, through=through, months=funds))
    second = encode(dict(equity, parent=digest(first), domestic=stocks))
    summary = dict(cut=through, sourceK=k, cotahist=files, rejected=reasons)
    for name, old, new, blob in (("j", prior["months"], funds, first),
                                 ("k", equity["domestic"], stocks, second)):
        def keys(data):
            return {(x["symbol"], x["month"]) for x in data}
        summary[name] = dict(previous=len(old), current=len(new), gained=len(keys(new)-keys(old)),
                             lost=len(keys(old)-keys(new)), version=digest(blob))
        write(base / (digest(blob) + ".json"), blob)
    for name in ("j", "k"):
        write(base / f"release24{name}.txt", summary[name]["version"].encode())
    write(root / "24-official.json", encode(summary))
    print(summary["j"], summary["k"], reasons)


if __name__ == "__main__":
    run(Path("build"))
