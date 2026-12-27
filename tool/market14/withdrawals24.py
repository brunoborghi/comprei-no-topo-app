"""Read-only comparison of the replay with the reserved statement used by cost_trace."""
from collections import Counter, defaultdict
from decimal import Decimal
from pathlib import Path
import json
import sys
from cost_trace import read_statement


def compare(folder, statement):
    _, credits, checks = read_statement(statement)
    if checks["arithmetic_review"] or len(credits) != 617:
        raise ValueError("unexpected statement scope or arithmetic")
    evidence = defaultdict(list)
    for symbol, day, gross, _ in credits:
        evidence[symbol, day].append(gross)
    entries = json.loads((folder / "inv14-p0-private.json").read_bytes(), parse_float=Decimal)
    sales = [row for row in entries if "Unmatched" in row]
    if len(sales) != 595:
        raise ValueError("unexpected withdrawal scope")
    amounts = defaultdict(list)
    for row in sales:
        amounts[row["key"], row["Date"]].append(row["Requested"])
    flagged = [row for row in sales if row["Unmatched"] > Decimal("0.01")]
    result = Counter()
    for row in flagged:
        key = row["key"], row["Date"]
        if row["Date"] > "2026-03-18":
            result["outside_statement"] += 1
        elif sorted(amounts[key]) == sorted(evidence[key]):
            result["matching_gross_group"] += 1
        elif row["Requested"] in evidence[key]:
            result["gross_only_in_divergent_group"] += 1
        else:
            result["gross_review"] += 1
    return dict(documents=1, credits=len(credits), withdrawals=len(sales),
                flagged=len(flagged), instruments=len({x["key"] for x in flagged}), states=result)


if __name__ == "__main__":
    print(json.dumps(compare(*map(Path, sys.argv[1:]))))
