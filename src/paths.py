"""Repo paths in one place. Override any of them with an environment variable."""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")
RAW = os.environ.get("DIRTYBENCH_RAW", os.path.join(DATA, "raw"))
DBS = os.environ.get("DIRTYBENCH_DBS", os.path.join(DATA, "warehouses"))
ANSWERS = os.environ.get("DIRTYBENCH_ANSWERS", os.path.join(DATA, "answers.json"))
MANUAL = os.path.join(DATA, "manual_flags.json")
RESULTS = os.path.join(ROOT, "results")
TRACES = os.environ.get("DIRTYBENCH_TRACES", os.path.join(RESULTS, "traces"))
