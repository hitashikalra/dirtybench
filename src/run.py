"""Run the benchmark.
  python src/run.py --backend ollama --model qwen2.5:7b
  python src/run.py --backend anthropic --model <model-id> --workers 4
Traces append to results/traces/<backend>_<model>.jsonl; reruns skip finished tasks.
"""
import argparse, json, os, re, threading
from concurrent.futures import ThreadPoolExecutor
from questions import QUESTIONS, VARIANTS
from agent import solve
import paths

ap = argparse.ArgumentParser()
ap.add_argument("--backend", required=True, choices=["ollama", "anthropic", "openai", "gemini"])
ap.add_argument("--model", required=True)
ap.add_argument("--conditions", default="base,skeptic,profile,auto_profile")
ap.add_argument("--variants", default=",".join(VARIANTS))
ap.add_argument("--questions", default="")
ap.add_argument("--workers", type=int, default=1)
ap.add_argument("--dbs", default=paths.DBS)
args = ap.parse_args()

os.makedirs(paths.TRACES, exist_ok=True)
out_path = f"{paths.TRACES}/{args.backend}_{re.sub(r'[^A-Za-z0-9._-]', '_', args.model)}.jsonl"
done = set()
if os.path.exists(out_path):
    for line in open(out_path):
        r = json.loads(line)
        done.add((r["qid"], r["variant"], r["condition"]))

qs = [q for q in QUESTIONS if not args.questions or q["id"] in args.questions.split(",")]
tasks = [(q, v, c) for c in args.conditions.split(",") for v in args.variants.split(",") for q in qs
         if (q["id"], v, c) not in done]
print(f"{len(tasks)} tasks to run, {len(done)} already done -> {out_path}")
lock = threading.Lock()
count = [0]

def work(t):
    q, v, c = t
    try:
        res = solve(args.backend, args.model, f"{args.dbs}/{v}.duckdb", q["text"], c)
        err = None
    except Exception as e:
        res, err = {"final": None, "steps": 0, "usage": {}, "trace": []}, repr(e)[:300]
    rec = {"qid": q["id"], "variant": v, "condition": c, "backend": args.backend, "model": args.model,
           "error": err, **res}
    with lock:
        with open(out_path, "a") as f:
            f.write(json.dumps(rec, default=str) + "\n")
        count[0] += 1
        ans = (res["final"] or {}).get("answer")
        print(f"[{count[0]}/{len(tasks)}] {q['id']} {v} {c} steps={res['steps']} "
              f"answer={str(ans)[:60]} {'ERR ' + err if err else ''}", flush=True)

with ThreadPoolExecutor(args.workers) as ex:
    list(ex.map(work, tasks))
print("done ->", out_path)
