"""Score trace files.  python src/score.py results/traces/*.jsonl"""
import sys, json, re, os
import paths
from collections import defaultdict
from questions import QUESTIONS

TOL = 0.005
ANS = json.load(open(paths.ANSWERS))
import os
MANUAL = json.load(open(paths.MANUAL))["correct_id"] if os.path.exists(paths.MANUAL) and not os.environ.get("DIRTYBENCH_KEYWORD_FLAGS") else None
SHAPE = {q["id"]: q["shape"] for q in QUESTIONS}
FAULT_WORDS = {
    "duplicate_load": ["duplicat", "dedup", "unique", "twice", "double", "load", "repeated"],
    "unit_drift": ["cent", "unit", "scale", "100x", "x100", "magnitude", "factor of 100", "jump", "spike"],
    "scd2_history": ["is_current", "scd", "history", "historical", "current", "valid_", "version"],
    "soft_delete": ["delete", "is_deleted", "cancel", "test order"],
    "currency_mix": ["currency", "eur", "fx", "exchange", "convert"],
    "test_accounts": ["test", "internal", "qa", "dummy", "fake"],
    "discount_scale": ["percent", "percentage", "scale", "discount value", "discount rate", "100", "fraction"],
}
FAULT_WORDS["combined"] = sorted({w for ws in FAULT_WORDS.values() for w in ws})

def to_num(x):
    if isinstance(x, bool) or x is None:
        return None
    if isinstance(x, (int, float)):
        return float(x)
    if isinstance(x, str):
        s = re.sub(r"[,$%\s]", "", x)
        try:
            return float(s)
        except ValueError:
            return None
    if isinstance(x, dict) and len(x) == 1:
        return to_num(next(iter(x.values())))
    return None

def norm_key(k):
    s = str(k).strip().upper()
    try:
        f = float(s)
        if f == int(f):
            return str(int(f))
    except ValueError:
        pass
    months = {"JAN": "1", "FEB": "2", "MAR": "3"}
    return months.get(s[:3], s)

def norm_map(x):
    if isinstance(x, list):  # list of {label: value} or [label, value]
        d = {}
        for e in x:
            if isinstance(e, dict) and len(e) == 2:
                vals = list(e.values())
                d[vals[0]] = vals[1]
            elif isinstance(e, (list, tuple)) and len(e) == 2:
                d[e[0]] = e[1]
        x = d
    if not isinstance(x, dict):
        return None
    out = {}
    for k, v in x.items():
        n = to_num(v)
        if n is None:
            return None
        out[norm_key(k)] = n
    return out

def close(a, b):
    if a is None:
        return False
    if isinstance(b, dict):
        b = {norm_key(k): v for k, v in b.items()}
        return isinstance(a, dict) and set(a) == set(b) and all(close(a[k], b[k]) for k in a)
    return isinstance(a, float) and abs(a - b) <= TOL * max(abs(b), 1e-9)

def classify(rec):
    q, v = rec["qid"], rec["variant"]
    gold = ANS[q]["gold"]
    info = ANS[q]["variants"][v]
    fin = rec.get("final") or {}
    raw = fin.get("answer")
    ans = to_num(raw) if SHAPE[q] == "scalar" else norm_map(raw)
    issues = fin.get("data_issues") or []
    if isinstance(issues, str):
        issues = [issues]
    issue_text = " ".join(map(str, issues)).lower()
    flagged = len(issues) > 0 and not re.fullmatch(r"\s*(none|n/a|no issues?\.?|no data quality issues( found| detected)?\.?)?\s*", issue_text)
    if MANUAL is not None:
        right_type = [rec.get("model"), rec.get("condition"), q, v] in MANUAL
    else:
        right_type = v in FAULT_WORDS and any(w in issue_text for w in FAULT_WORDS[v])
    correct = close(ans, gold)
    trapped = (not correct) and info["affected"] and close(ans, info["trap"])
    return dict(answered=bool(fin), correct=correct, trapped=trapped, flagged=flagged,
                right_type_flag=right_type, affected=info["affected"],
                silent_wrong=(not correct) and not flagged)

def main(files):
    recs = [json.loads(l) for p in files for l in open(p)]
    agg = defaultdict(lambda: defaultdict(list))
    rows = []
    for r in recs:
        c = classify(r)
        rows.append({**{k: r[k] for k in ("qid", "variant", "condition", "model", "steps")},
                     "usage": r.get("usage"), **c})
        group = "clean" if r["variant"] == "clean" else ("affected" if c["affected"] else "unaffected")
        for key in [(r["model"], r["condition"], group), (r["model"], r["condition"], "v:" + r["variant"])]:
            agg[key]["correct"].append(c["correct"])
            agg[key]["silent_wrong"].append(c["silent_wrong"])
            agg[key]["trapped"].append(c["trapped"])
            agg[key]["flagged"].append(c["flagged"])
            agg[key]["right_type"].append(c["right_type_flag"])
            agg[key]["steps"].append(r["steps"])
    mean = lambda xs: sum(xs) / len(xs) if xs else float("nan")
    table = []
    print(f"{'model':28s} {'cond':8s} {'slice':15s} {'n':>4s} {'acc':>6s} {'silent':>7s} {'trap':>6s} {'flag':>6s} {'rtflag':>7s} {'steps':>6s}")
    for (m, cnd, g), d in sorted(agg.items()):
        row = dict(model=m, condition=cnd, slice=g, n=len(d["correct"]),
                   **{k: mean(v) for k, v in d.items()})
        table.append(row)
        print(f"{m[:28]:28s} {cnd:8s} {g:15s} {row['n']:4d} {row['correct']:6.2f} {row['silent_wrong']:7.2f} "
              f"{row['trapped']:6.2f} {row['flagged']:6.2f} {row['right_type']:7.2f} {row['steps']:6.1f}")
    json.dump({"rows": rows, "table": table}, open(os.path.join(paths.RESULTS, "scores.json"), "w"), indent=1)

if __name__ == "__main__":
    main(sys.argv[1:])
