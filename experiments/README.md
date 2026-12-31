# experiments/

| File | What it does |
|---|---|
| `configs/paper_v2.json` | The exact setup behind every number in the paper: 2 models, 20 questions, 9 variants, 4 conditions (1,440 tasks) |
| `configs/smoke_test.json` | One task, to check the model server and harness |
| `configs/frontier_example.json` | Template for adding API models (set the API key in your shell first) |
| `run_experiment.py` | Runs every model in a config: `python experiments/run_experiment.py experiments/configs/paper_v2.json` |
| `run_all_macos.sh` | One command on a Mac: builds warehouses, starts Ollama, runs the paper config, rebuilds results |
| `reproduce_paper.sh` | Rebuilds every table, figure and export from the committed traces, without calling a model |

Runs append to `results/traces/<backend>_<model>.jsonl` and skip tasks that already finished, so a stopped run can be restarted with the same command.
