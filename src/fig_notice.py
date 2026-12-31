"""Figure: from noticing to fixing. For each model x condition on affected trials:
any flag, correct identification (hand-labelled), repair attempt in SQL, correct answer."""
import json, sys, collections
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import score
from attempts import attempted
out = sys.argv[1]; files = sys.argv[2:]
recs = [json.loads(l) for p in files for l in open(p)]
CONDS = ["base", "skeptic", "profile", "auto_profile"]
CN = {"base": "base", "skeptic": "skeptic", "profile": "profile\ntool", "auto_profile": "auto-\nprofile"}
PRETTY = {"llama3.1:8b": "Llama-3.1-8B", "qwen2.5:7b": "Qwen2.5-7B"}
models = sorted({r["model"] for r in recs}, key=lambda m: (m.startswith(("qwen", "llama")), m))
agg = collections.defaultdict(lambda: collections.Counter())
for r in recs:
    if r["variant"] == "clean": continue
    c = score.classify(r)
    if not c["affected"]: continue
    k = (r["model"], r["condition"])
    agg[k]["n"] += 1; agg[k]["flag"] += c["flagged"]; agg[k]["id"] += c["right_type_flag"]
    agg[k]["attempt"] += attempted(r); agg[k]["correct"] += c["correct"]
metrics = [("flag", "Raised any flag", "#BBBBBB"), ("id", "Named the real fault", "#DD8452"),
           ("attempt", "Tried a repair in SQL", "#8172B3"), ("correct", "Correct answer", "#55A868")]
fig, axes = plt.subplots(1, len(models), figsize=(7.0, 2.6), sharey=True, squeeze=False)
for ax, m in zip(axes[0], models):
    w = 0.8 / len(metrics)
    for j, (key, lab, col) in enumerate(metrics):
        ys = [100 * agg[(m, c)][key] / max(agg[(m, c)]["n"], 1) for c in CONDS]
        ax.bar([i + (j - 1.5) * w for i in range(len(CONDS))], ys, w, label=lab, color=col)
    ax.set_xticks(range(len(CONDS))); ax.set_xticklabels([CN[c] for c in CONDS], fontsize=8)
    ax.set_title(PRETTY.get(m, m), fontsize=8); ax.grid(axis="y", alpha=0.3); ax.tick_params(axis="y", labelsize=8)
    ax.set_ylim(0, 30)
axes[0][0].set_ylabel("% of affected trials", fontsize=7.5)
h, l = axes[0][0].get_legend_handles_labels()
fig.legend(h, l, loc="upper center", ncol=4, fontsize=7.5, frameon=False)
fig.tight_layout(rect=(0, 0, 1, 0.88))
fig.savefig(out)
for k, v in sorted(agg.items()): print(k, dict(v))
