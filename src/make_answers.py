"""Compute gold (clean) answers, trap (naive) answers, and verify that the
careful repair recovers gold on every faulted variant. Writes answers.json."""
import sys, json, duckdb
import paths
from questions import QUESTIONS, REPAIR, with_repair

DBS = sys.argv[1] if len(sys.argv) > 1 else paths.DBS
TOL = 0.005

def run(variant, sql, shape):
    con = duckdb.connect(f"{DBS}/{variant}.duckdb", read_only=True)
    rows = con.execute(sql).fetchall()
    con.close()
    if shape == "scalar":
        return float(rows[0][0])
    return {str(k): float(v) for k, v in rows}

def close(a, b, tol=TOL):
    if isinstance(a, dict):
        return set(a) == set(b) and all(close(a[k], b[k], tol) for k in a)
    return abs(a - b) <= tol * max(abs(b), 1e-9)

out, bad = {}, 0
for q in QUESTIONS:
    gold = run("clean", q["sql"], q["shape"])
    entry = {"gold": gold, "variants": {}}
    for v in REPAIR:
        trap = run(v, q["sql"], q["shape"])
        careful = run(v, with_repair(q["sql"], v), q["shape"])
        ok = close(careful, gold)
        bad += not ok
        entry["variants"][v] = {"trap": trap, "affected": not close(trap, gold), "repair_ok": ok}
    out[q["id"]] = entry

json.dump(out, open(paths.ANSWERS, "w"), indent=1)
print("repair failures:", bad)
print("variant      " + " ".join(q["id"] for q in QUESTIONS))
for v in REPAIR:
    print(f"{v:13s}" + " ".join(("  X " if out[q['id']]['variants'][v]['affected'] else "  . ") for q in QUESTIONS))
