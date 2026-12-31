# results/

| Path | What it is |
|---|---|
| `traces/*.jsonl` | Every agent run, one JSON line per task (1,440 total): question, variant, condition, every turn's action and observation, final answer, reported issues, tokens |
| `summary.csv` | One row per task: outcome (correct / trapped / silent), flags, hand-labelled fault identification, repair attempt, steps, tokens, answer |
| `score_table.txt` | Accuracy, silent failure, trap and flag rates by model, condition and slice |
| `tables/tables.tex` | The paper's results tables (LaTeX) |
| `tables/summary.json` | The numbers behind the tables, with Wilson intervals and McNemar tests |
| `tables/attempts.json` | How often the agent's SQL tried to repair the fault |
| `tables/usage.json` | Token usage per model |
| `figures/notice.pdf` | Figure 2 in the paper (noticing vs fixing) |

Everything here except `traces/` is rebuilt by `bash experiments/reproduce_paper.sh`.

Trace fields: `qid`, `variant`, `condition`, `backend`, `model`, `final` (`{"answer": ..., "data_issues": [...]}`), `trace` (list of `{"act", "obs", "raw"}`), `steps`, `usage` (`{"in", "out"}` tokens), `error`.
