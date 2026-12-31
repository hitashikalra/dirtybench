"""Repair-attempt analysis: did the agent's SQL touch the construct needed to repair the fault?"""
import json, glob, re, sys, os, collections
import score, paths
PAT = {
    "currency_mix": r"fx_rate|currency_code",
    "soft_delete": r"is_deleted",
    "scd2_history": r"is_current|valid_(from|to)",
    "test_accounts": r"internal_test|test_account|900000",
    "duplicate_load": r"row_number|qualify|group by\s+order_id\s*,\s*line_number|distinct\s+order_id\s*,\s*line_number",
    "unit_drift": r"/\s*100\b|\*\s*0\.01",
    "discount_scale": r"/\s*100\b|\*\s*0\.01",
}
PAT["combined"] = "|".join(PAT.values())
def attempted(r):
    qs = " ".join(str((t.get("act") or {}).get("query", "")) for t in r["trace"]).lower()
    return bool(re.search(PAT[r["variant"]], qs))
if __name__ == "__main__":
    recs = [json.loads(l) for p in sys.argv[1:] for l in open(p)]
    agg = collections.defaultdict(lambda: [0, 0, 0])
    for r in recs:
        if r["variant"] == "clean": continue
        c = score.classify(r)
        if not c["affected"]: continue
        a = attempted(r)
        k = (r["model"], r["condition"])
        agg[k][0] += 1; agg[k][1] += a; agg[k][2] += a and c["correct"]
    out = {f"{m}|{c}": dict(n=n, attempts=a, attempt_correct=ok) for (m, c), (n, a, ok) in sorted(agg.items())}
    for k, v in out.items(): print(k, v)
    os.makedirs(os.path.join(paths.RESULTS, "tables"), exist_ok=True)
    json.dump(out, open(os.path.join(paths.RESULTS, "tables", "attempts.json"), "w"), indent=1)
