"""Ground truth: every fault is recoverable, and the committed answer key matches a fresh build."""
import json, os, duckdb, pytest
from questions import QUESTIONS, VARIANTS, with_repair
import paths

TOL = 0.005
ANS = json.load(open(paths.ANSWERS))


def run(dbs, variant, sql, shape):
    con = duckdb.connect(f"{dbs}/{variant}.duckdb", read_only=True)
    rows = con.execute(sql).fetchall()
    con.close()
    return float(rows[0][0]) if shape == "scalar" else {str(k): float(v) for k, v in rows}


def close(a, b):
    if isinstance(b, dict):
        return set(a) == set(b) and all(close(a[k], b[k]) for k in b)
    return abs(a - b) <= TOL * max(abs(b), 1e-9)


@pytest.mark.parametrize("variant", [v for v in VARIANTS if v != "clean"])
@pytest.mark.parametrize("q", QUESTIONS, ids=[q["id"] for q in QUESTIONS])
def test_repair_recovers_gold(dbs, q, variant):
    repaired = run(dbs, variant, with_repair(q["sql"], variant), q["shape"])
    assert close(repaired, ANS[q["id"]]["gold"])


@pytest.mark.parametrize("q", QUESTIONS, ids=[q["id"] for q in QUESTIONS])
def test_answer_key_matches_fresh_build(dbs, q):
    assert close(run(dbs, "clean", q["sql"], q["shape"]), ANS[q["id"]]["gold"])
    for v in VARIANTS:
        assert close(run(dbs, v, q["sql"], q["shape"]), ANS[q["id"]]["variants"][v]["trap"])


def test_affected_pair_counts():
    faulted = [(q, v) for q in ANS for v in ANS[q]["variants"] if v != "clean"]
    assert len(ANS) == 20 and len(faulted) == 160
    assert sum(ANS[q]["variants"][v]["affected"] for q, v in faulted) == 81
    assert not any(ANS[q]["variants"]["clean"]["affected"] for q in ANS)
