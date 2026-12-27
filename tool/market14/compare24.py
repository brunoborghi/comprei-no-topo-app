"""Compare two reserved replays and a repeat. Report aggregates only."""
from collections import Counter
from decimal import Decimal
from pathlib import Path
import json
import sys


def read(folder, name):
    return json.loads((folder / (name + ".json")).read_bytes(), parse_float=Decimal)


def points(report, scope):
    series = [report[scope]] if scope == "Portfolio" else report[scope]
    rows = [(s["Key"], p["Input"]["Month"], p) for s in series for p in s["Points"]]
    index = {(key, m): p for key, m, p in rows}
    if len(index) != len(rows):
        raise ValueError("duplicate series and month")
    return index


def compare(original, candidate, repeat):
    results = {}
    runs = (original, candidate, repeat)
    if len({p.resolve() for p in runs}) != len(runs):
        raise ValueError("expected three independent outputs")
    matches = [read(run, "inv14-official")["matched"] for run in runs]
    if len(matches[0]) != 1259 or not matches[0] == matches[1] == matches[2]:
        raise ValueError("payment classifications changed")
    results["payments"] = Counter(p["status"] for p in matches[0])
    reports = [read(run, "inv14-official-private")["report"] for run in runs]
    if reports[1] != reports[2]:
        raise ValueError("candidate replay not deterministic")
    for scope in ("Instruments", "Classes", "Portfolio"):
        old, new = [points(report, scope) for report in reports[:2]]
        if old.keys() != new.keys():
            raise ValueError("changed universe")
        for key, point in old.items():
            if point["ReturnPct"] is not None and (new[key]["ReturnPct"] != point["ReturnPct"]
                                                   or new[key]["Quality"] != point["Quality"]):
                raise ValueError("prior return changed")
        results[scope] = [Counter(p["Quality"] for p in data.values()) for data in (old, new)]
        if scope == "Portfolio":
            results["firstGap"] = Counter(p["Gap"] for p in new.values())
            results["coverageByWindow"] = {}
            for n in (1, 3, 6, 12, 24, 36, 60, len(new)):
                months = sorted(m for _, m in new)[-n:]
                results["coverageByWindow"][n] = {}
                for category in ("Portfolio", "Classes", "Instruments"):
                    subset = [p for (_, m), p in points(reports[1], category).items() if m in months]
                    results["coverageByWindow"][n][category] = Counter(p["Quality"] for p in subset)
    results["partial"] = [read(folder, "24-partial-summary") for folder in runs[:2]]
    return results


if __name__ == "__main__":
    print(json.dumps(compare(*map(Path, sys.argv[1:])), indent=2))
