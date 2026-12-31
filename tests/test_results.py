"""The committed traces reproduce the paper's headline numbers."""
import glob, json, os
import score, paths

RECS = [json.loads(l) for p in sorted(glob.glob(os.path.join(paths.TRACES, "*.jsonl"))) for l in open(p)]


def test_trace_count():
    assert len(RECS) == 1440
    assert {r["model"] for r in RECS} == {"qwen2.5:7b", "llama3.1:8b"}


def test_headline_numbers():
    c = [(r, score.classify(r)) for r in RECS]
    aff = [x for r, x in c if x["affected"] and r["variant"] != "clean"]
    assert len(aff) == 648
    assert sum(x["correct"] for x in aff) == 6
    assert sum(x["silent_wrong"] for x in aff) == 596
    wrong = [x for x in aff if not x["correct"]]
    assert sum(x["trapped"] for x in wrong) == 541
    auto = [x for r, x in c if r["condition"] == "auto_profile" and x["affected"] and r["variant"] != "clean"]
    assert sum(x["correct"] for x in auto) == 0
    assert sum(x["right_type_flag"] for x in aff) == 10
