# tests/

Run with `python -m pytest tests` (about 40 seconds; builds the warehouses into a temp folder).

| File | What it checks |
|---|---|
| `test_warehouse.py` | All 9 warehouses build, and each fault does exactly what the paper says (June duplicates, 100x from 1997, discount scale from mid-1996, one current SCD row per customer, and so on) |
| `test_answers.py` | The repair recovers the gold answer for all 160 faulted question-variant pairs, the committed answer key matches a fresh build, and 81 pairs are affected |
| `test_scoring.py` | Tolerance, answer formats, trap detection, and what counts as a flag |
| `test_agent.py` | Action parsing, the SQL tool, the profiler, and scripted naive and careful agents (naive hits every trap, careful scores 100%) |
| `test_results.py` | The committed traces reproduce the paper's headline numbers |
