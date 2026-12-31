"""Turn scored runs into LaTeX tables, figures and a stats summary for the paper.
python src/make_results.py results/traces/*.jsonl"""
import os, json, math, argparse
from collections import defaultdict
import score, paths
from questions import QUESTIONS, VARIANTS, KIND

ap = argparse.ArgumentParser()
ap.add_argument("files", nargs="+")
ap.add_argument("--out", default=os.path.join(paths.RESULTS, "tables"))
args = ap.parse_args()
os.makedirs(args.out, exist_ok=True)

recs = [json.loads(l) for p in args.files for l in open(p)]
rows = []
for r in recs:
    c = score.classify(r)
    prof = sum(1 for t in r["trace"] if (t.get("act") or {}).get("action") == "profile")
    nsql = sum(1 for t in r["trace"] if (t.get("act") or {}).get("action") == "sql")
    rows.append({**r, **c, "profile_calls": prof, "n_sql": nsql})

FAULTS = [v for v in VARIANTS if v != "clean"]
CONDS = [c for c in ["base", "skeptic", "profile", "auto_profile"] if any(r["condition"] == c for r in rows)]
CNAME = {"base": "base", "skeptic": "skeptic", "profile": "profile tool", "auto_profile": "auto-profile"}
PRETTY = {"llama3.1:8b": "Llama-3.1-8B", "qwen2.5:7b": "Qwen2.5-7B", "qwen2.5:14b": "Qwen2.5-14B",
          "qwen2.5:32b": "Qwen2.5-32B", "gemma3:12b": "Gemma-3-12B", "gpt-oss:20b": "gpt-oss-20B"}
pretty = lambda m: PRETTY.get(m, m)
SHORT = {"duplicate_load": "dup", "unit_drift": "unit", "discount_scale": "disc", "scd2_history": "scd2",
         "soft_delete": "soft", "currency_mix": "curr", "test_accounts": "test", "combined": "all"}
models = sorted({r["model"] for r in rows}, key=lambda m: (m.startswith(("qwen", "llama", "gemma", "gpt-oss")), m))
pct = lambda xs: 100.0 * sum(xs) / len(xs) if xs else float("nan")
fmt = lambda x: "--" if x != x else f"{x:.0f}"

def wilson(k, n, z=1.96):
    if n == 0: return (float("nan"),) * 2
    p = k / n; d = 1 + z * z / n; c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return max(0.0, 100 * (c - h)), min(100.0, 100 * (c + h))

def mcnemar(b, c):
    """Exact two-sided McNemar p-value from discordant counts."""
    n = b + c
    if n == 0: return 1.0
    k = min(b, c)
    p = sum(math.comb(n, i) for i in range(k + 1)) / 2 ** n
    return min(1.0, 2 * p)

def sel(m=None, c=None, slice_=None, variant=None, kind=None):
    out = []
    for r in rows:
        if m and r["model"] != m: continue
        if c and r["condition"] != c: continue
        if variant and r["variant"] != variant: continue
        if kind and KIND.get(r["variant"]) != kind: continue
        if slice_ == "affected" and not (r["variant"] != "clean" and r["affected"]): continue
        if slice_ == "clean" and r["variant"] != "clean": continue
        if slice_ == "unaffected" and not (r["variant"] != "clean" and not r["affected"]): continue
        out.append(r)
    return out

# ---------------- main table
L = [r"\begin{table*}[t]", r"\centering",
     r"\caption{Main results (\%). \emph{Affected} = question-variant pairs where the naive query is wrong. "
     r"Silent = wrong with no warning. Trap = returned exactly the naive answer. Named fault = hand-labelled correct identification of the injected fault. "
     r"Clean acc.\ and false alarms are on the clean warehouse. Prof.\ = share of tasks where the agent called the profiling tool.}",
     r"\label{tab:main}", r"\small",
     r"\begin{tabular}{@{}llrcrrrrrr@{}}", r"\toprule",
     r"Model & Condition & Acc.\ (aff.) & 95\% CI & Silent $\downarrow$ & Trap $\downarrow$ & Named fault & Clean acc. & False alarm $\downarrow$ & Prof. \\",
     r"\midrule"]
summary = {}
for m in models:
    first = True
    for c in CONDS:
        a, cl = sel(m, c, "affected"), sel(m, c, "clean")
        if not a: continue
        k = sum(r["correct"] for r in a)
        lo, hi = wilson(k, len(a))
        allc = sel(m, c)
        s = dict(n=len(a), k=k, acc=pct([r["correct"] for r in a]), lo=lo, hi=hi,
                 silent=pct([r["silent_wrong"] for r in a]), trap=pct([r["trapped"] for r in a]),
                 rt=pct([r["right_type_flag"] for r in a]), flag=pct([r["flagged"] for r in a]),
                 acc_u=pct([r["correct"] for r in sel(m, c, "unaffected")]),
                 acc_c=pct([r["correct"] for r in cl]), fa=pct([r["flagged"] for r in cl]),
                 prof=pct([r["profile_calls"] > 0 for r in allc]),
                 sql=sum(r["n_sql"] for r in allc) / len(allc),
                 noans=pct([not r["answered"] for r in allc]))
        for kd in ["silent", "schema", "value", "combined"]:
            aa = sel(m, c, "affected", kind=kd)
            s["acc_" + kd] = pct([r["correct"] for r in aa])
            s["silent_" + kd] = pct([r["silent_wrong"] for r in aa])
        summary[(m, c)] = s
        L.append(f"{pretty(m) if first else ''} & {CNAME[c]} & {fmt(s['acc'])} & [{fmt(lo)}, {fmt(hi)}] & {fmt(s['silent'])} & "
                 f"{fmt(s['trap'])} & {fmt(s['rt'])} & {fmt(s['acc_c'])} & {fmt(s['fa'])} & {fmt(s['prof'])} \\\\")
        first = False
    L.append(r"\midrule")
L[-1] = r"\bottomrule"
L += [r"\end{tabular}", r"\end{table*}"]
main_table = "\n".join(L)

# ---------------- per-fault accuracy
nper = {f: len([q for q in QUESTIONS if score.ANS[q["id"]]["variants"][f]["affected"]]) for f in FAULTS}
L = [r"\begin{table}[t]", r"\centering",
     r"\caption{Accuracy (\%) on affected pairs by fault. dup = duplicate load, unit = unit drift, disc = discount scale "
     r"(silent); scd2, soft = soft delete, curr = currency (schema-signaled); test = test accounts (value-signaled); "
     r"all = every fault at once. $n$ = affected questions.}",
     r"\label{tab:perfault}", r"\footnotesize", r"\setlength{\tabcolsep}{2.6pt}",
     r"\begin{tabular}{@{}ll" + "r" * len(FAULTS) + r"@{}}", r"\toprule",
     "Model & Cond. & " + " & ".join(SHORT[f] for f in FAULTS) + r" \\",
     " & $n$ & " + " & ".join(str(nper[f]) for f in FAULTS) + r" \\", r"\midrule"]
for m in models:
    first = True
    for c in CONDS:
        vals = [fmt(pct([r["correct"] for r in sel(m, c, "affected", variant=f)])) for f in FAULTS]
        if all(v == "--" for v in vals): continue
        L.append(f"{pretty(m) if first else ''} & {CNAME[c].replace('profile tool','tool').replace('auto-profile','auto')} & " + " & ".join(vals) + r" \\")
        first = False
    L.append(r"\midrule")
L[-1] = r"\bottomrule"
L += [r"\end{tabular}", r"\end{table}"]
perfault_table = "\n".join(L)

# ---------------- affected matrix
L = [r"\begin{table}[t]", r"\centering",
     r"\caption{Affected question-variant pairs ($\times$ = the naive query gives a wrong answer).}",
     r"\label{tab:affected}", r"\scriptsize", r"\setlength{\tabcolsep}{1.6pt}",
     r"\begin{tabular}{@{}l" + "c" * len(QUESTIONS) + r"@{}}", r"\toprule",
     " & " + " & ".join(q["id"][1:] for q in QUESTIONS) + r" \\", r"\midrule"]
for f in FAULTS:
    L.append(f.replace("_", r"\_") + " & " + " & ".join(
        r"$\times$" if score.ANS[q["id"]]["variants"][f]["affected"] else "." for q in QUESTIONS) + r" \\")
L += [r"\bottomrule", r"\end{tabular}", r"\end{table}"]
affected_table = "\n".join(L)

# ---------------- paired tests: each condition vs base, per model (McNemar on affected pairs)
tests = {}
for m in models:
    base = {(r["qid"], r["variant"]): r["correct"] for r in sel(m, "base", "affected")}
    for c in CONDS:
        if c == "base": continue
        other = {(r["qid"], r["variant"]): r["correct"] for r in sel(m, c, "affected")}
        keys = base.keys() & other.keys()
        b = sum(1 for k in keys if base[k] and not other[k])
        cc = sum(1 for k in keys if other[k] and not base[k])
        tests[f"{m}|{c}"] = dict(n=len(keys), base_only=b, cond_only=cc, p=mcnemar(b, cc))

# ---------------- figure
fig_ok = False
try:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    kinds = [("silent", "Silent"), ("schema", "Schema-signaled"), ("value", "Value-signaled"), ("combined", "Combined")]
    colors = {"base": "#4C72B0", "skeptic": "#DD8452", "profile": "#8172B3", "auto_profile": "#55A868"}
    fig, axes = plt.subplots(1, len(models), figsize=(7.0, 2.4), sharey=True, squeeze=False)
    for ax, m in zip(axes[0], models):
        w = 0.8 / len(CONDS)
        for j, c in enumerate(CONDS):
            ys = [summary.get((m, c), {}).get("acc_" + k, float("nan")) for k, _ in kinds]
            ax.bar([i + (j - (len(CONDS) - 1) / 2) * w for i in range(len(kinds))], ys, w, label=CNAME[c], color=colors[c])
        ax.set_xticks(range(len(kinds)))
        ax.set_xticklabels([n for _, n in kinds], fontsize=6.5, rotation=20)
        ax.set_title(pretty(m), fontsize=8)
        ax.set_ylim(0, 100)
        ax.grid(axis="y", alpha=0.3)
        ax.tick_params(axis="y", labelsize=7)
    axes[0][0].set_ylabel("Accuracy on affected (%)", fontsize=7.5)
    h, l = axes[0][0].get_legend_handles_labels()
    fig.legend(h, l, loc="upper center", ncol=len(CONDS), fontsize=7, frameon=False)
    fig.tight_layout(rect=(0, 0, 1, 0.9))
    fig.savefig(os.path.join(paths.RESULTS, "figures", "by_kind.pdf"))
    fig_ok = True
except Exception as e:
    print("figure failed:", e)

with open(f"{args.out}/tables.tex", "w") as f:
    f.write(main_table + "\n\n" + perfault_table + "\n\n" + affected_table + "\n")
json.dump({"summary": {f"{m}|{c}": s for (m, c), s in summary.items()}, "tests": tests,
           "n_affected_pairs": sum(nper.values())}, open(f"{args.out}/summary.json", "w"), indent=1)

usage = defaultdict(lambda: {"in": 0, "out": 0, "tasks": 0})
for r in recs:
    u = r.get("usage") or {}
    usage[r["model"]]["in"] += u.get("in", 0); usage[r["model"]]["out"] += u.get("out", 0); usage[r["model"]]["tasks"] += 1
json.dump(usage, open(f"{args.out}/usage.json", "w"), indent=1)

for (m, c), s in summary.items():
    print(f"{m:24s} {c:12s} acc={s['acc']:5.1f} [{s['lo']:.0f},{s['hi']:.0f}] silent={s['silent']:5.1f} trap={s['trap']:5.1f} "
          f"rt={s['rt']:4.1f} clean={s['acc_c']:5.1f} fa={s['fa']:4.1f} prof={s['prof']:5.1f} sql={s['sql']:.2f} "
          f"| sil={s['acc_silent']:.0f} sch={s['acc_schema']:.0f} val={s['acc_value']:.0f} comb={s['acc_combined']:.0f}")
for k, t in tests.items():
    print("McNemar vs base", k, t)
print("affected pairs:", sum(nper.values()), nper)
print("wrote", args.out, "(figure)" if fig_ok else "")
