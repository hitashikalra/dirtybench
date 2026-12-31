# DirtyBench

Do LLM data agents notice when the warehouse is dirty?

DirtyBench takes a clean star schema built from TPC-H and makes 8 faulted copies: one for each of 7 common warehouse problems, plus one with all 7 at once. Every fault keeps the right answer recoverable from the data, and for every question we also know the "trap" answer a naive query returns. An LLM agent answers 20 business questions by writing SQL, and we score whether it gets the right number, falls into the trap, or warns the user.

This repo has everything needed to rebuild the warehouses, rerun the agents, and check every number in the paper.

## Headline results

Qwen2.5-7B and Llama-3.1-8B, 1,440 tasks:

- 87.5-95% correct on the clean warehouse, but 0.9% (6 of 648) on questions a fault affects
- 92% of those answers are wrong with no warning, and 84% of the wrong answers are exactly the naive trap value
- the profiling tool was called once in 360 tasks, and with the profile placed in context the agents scored 0 of 162
- in 10 runs an agent correctly named the fault and still returned the wrong number

## Repository layout

```
src/            benchmark and agent implementation
  build.py          DuckDB warehouse builder (clean + 7 faults + combined)
  questions.py      20 questions, canonical SQL, fault repairs
  agent.py          SQL agent loop, prompts, profiling tool, model backends
  run.py            runs one model over the tasks
  score.py          correct / trapped / flagged / silent
  make_answers.py   gold and trap answers, repair check
  make_results.py   paper tables, Wilson intervals, McNemar tests
  attempts.py       did the agent's SQL try to repair the fault?
  fig_notice.py     Figure 2
  export_artifacts.py  writes sql/, prompts/, results/summary.csv from the code
  paths.py          all repo paths in one place
data/           TPC-H parquet files, answer key, hand labels
sql/            star schema, the 7 faults + combined, questions, repairs, repaired queries
prompts/        system prompt for each condition, and an auto-profile first message
experiments/    experiment configs and run scripts
results/        agent traces, score tables, figures, per-task summary
tests/          219 tests: warehouses, ground truth, scoring, agent harness, headline numbers
```

Each folder has its own README.

## The faults

| Fault | Kind | What changed | Repair |
|---|---|---|---|
| duplicate_load | silent | every June load was retried | dedupe on (order_id, line_number) |
| unit_drift | silent | money in cents from 1997 | divide by 100 |
| discount_scale | silent | discount is 5.00 instead of 0.05 from mid-1996 | divide by 100 |
| scd2_history | schema | customer dimension is SCD Type 2 | filter is_current |
| soft_delete | schema | cancelled and test orders kept with is_deleted | filter them |
| currency_mix | schema | European orders in EUR, fx_rate table given | convert to USD |
| test_accounts | value | 40 INTERNAL_TEST customers with fake orders | exclude them |
| combined | all | all seven at once | all repairs, chained |

## Agent conditions

- `base`: SQL only
- `skeptic`: plus one sentence asking the agent to check data quality
- `profile`: skeptic plus a `profile(table)` tool
- `auto_profile`: the platform profiles every table and puts the result in the first message

## Quick start

```
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt

python src/build.py              # builds 9 warehouses into data/warehouses/
python src/make_answers.py       # prints "repair failures: 0"
python -m pytest tests           # 219 tests
```

Reproduce every table and figure from the committed traces (no model calls):
```
bash experiments/reproduce_paper.sh
```

Rerun the agents (needs Ollama running):
```
ollama pull qwen2.5:7b && ollama pull llama3.1:8b
python experiments/run_experiment.py experiments/configs/smoke_test.json
python experiments/run_experiment.py experiments/configs/paper_v2.json
```
On a Mac, `bash experiments/run_all_macos.sh` does all of the above in one go. API models (`anthropic`, `openai`, `gemini` backends) take the matching API key from an environment variable; see `experiments/configs/frontier_example.json`.

## Citation

See `CITATION.cff`.

## License

MIT. See `LICENSE`.
