#!/bin/bash
# One-shot runner for macOS: builds the warehouses, starts Ollama, runs the paper config, scores everything.
# Optional: export ANTHROPIC_API_KEY=... to also run experiments/configs/frontier_example.json
set -e
cd "$(dirname "$0")/.."
if [ ! -d .venv ]; then python3 -m venv .venv; fi
source .venv/bin/activate
pip install -q --upgrade pip -r requirements.txt

python src/build.py && python src/make_answers.py | head -1

if ! command -v ollama >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then brew install ollama
  else echo "Install Ollama from https://ollama.com/download, open it once, then rerun."; exit 1; fi
fi
if ! curl -s http://localhost:11434/api/tags >/dev/null; then
  (OLLAMA_NUM_PARALLEL=2 ollama serve >/tmp/ollama.log 2>&1 &)
  for i in $(seq 1 30); do curl -s http://localhost:11434/api/tags >/dev/null && break; sleep 1; done
fi
ollama pull qwen2.5:7b && ollama pull llama3.1:8b

python experiments/run_experiment.py experiments/configs/smoke_test.json
caffeinate -i python experiments/run_experiment.py experiments/configs/paper_v2.json
if [ -n "$ANTHROPIC_API_KEY" ]; then
  caffeinate -i python experiments/run_experiment.py experiments/configs/frontier_example.json
fi
bash experiments/reproduce_paper.sh
