"""Run every model in an experiment config.

  python experiments/run_experiment.py experiments/configs/paper_v2.json

Traces go to results/traces/<backend>_<model>.jsonl. Reruns skip tasks that already finished.
The fixed agent settings (temperature 0, 10 turns, 30 rows) live in src/agent.py; the config records them.
"""
import json, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, os.path.join(ROOT, "src"))
from questions import QUESTIONS, VARIANTS  # noqa: E402

cfg = json.load(open(sys.argv[1]))
variants = VARIANTS if cfg.get("variants", "all") == "all" else cfg["variants"]
questions = [q["id"] for q in QUESTIONS] if cfg.get("questions", "all") == "all" else cfg["questions"]
print(f"== {cfg['name']}: {len(cfg['models'])} model(s) x {len(questions)} questions x "
      f"{len(variants)} variants x {len(cfg['conditions'])} conditions")
for m in cfg["models"]:
    cmd = [sys.executable, os.path.join(ROOT, "src", "run.py"), "--backend", m["backend"], "--model", m["model"],
           "--conditions", ",".join(cfg["conditions"]), "--variants", ",".join(variants),
           "--questions", ",".join(questions), "--workers", str(m.get("workers", 1))]
    print("==", " ".join(cmd[1:]))
    subprocess.run(cmd, check=True, cwd=ROOT)
