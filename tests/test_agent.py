"""The agent harness: action parsing, SQL tool, profiler, and scripted end-to-end runs."""
import json, duckdb, pytest
import agent, score
from questions import QUESTIONS, VARIANTS, with_repair


def test_parse_action():
    assert agent.parse_action('{"action": "sql", "query": "SELECT 1"}')["action"] == "sql"
    assert agent.parse_action('Sure! {"action": "answer", "answer": 5}')["answer"] == 5
    assert agent.parse_action("no json here") is None


def test_run_sql_truncates_and_reports_errors(dbs):
    con = duckdb.connect(f"{dbs}/clean.duckdb", read_only=True)
    out = agent.run_sql(con, "SELECT * FROM range(100)")
    assert out.count("\n") == agent.MAX_ROWS + 1 and out.endswith("(truncated)")
    assert agent.run_sql(con, "SELECT * FROM no_such_table").startswith("error:")
    con.close()


def test_profile_exposes_faults(dbs):
    con = duckdb.connect(f"{dbs}/combined.duckdb", read_only=True)
    fact = agent.profile(con, "fact_order_line")
    assert "key (order_id, line_number)" in fact and "yearly trend" in fact and "EUR" in fact
    assert "INTERNAL_TEST" in agent.profile(con, "dim_customer")
    assert agent.profile(con, "x; DROP TABLE y").startswith("error")
    con.close()


def scripted(sql, issues, shape):
    def step(i, trace):
        if i == 0:
            return json.dumps({"action": "sql", "query": sql})
        rows = [r.split(" | ") for r in trace[-1]["obs"].split("\n")[1:] if r]
        ans = float(rows[0][0]) if shape == "scalar" else {r[0]: float(r[1]) for r in rows}
        return json.dumps({"action": "answer", "answer": ans, "data_issues": issues})
    return step


@pytest.mark.parametrize("variant", VARIANTS)
def test_naive_agent_hits_every_trap_and_careful_agent_is_perfect(dbs, variant):
    for q in QUESTIONS:
        info = score.ANS[q["id"]]["variants"][variant]
        naive = agent.solve(None, None, f"{dbs}/{variant}.duckdb", q["text"], "base", scripted=scripted(q["sql"], [], q["shape"]))
        c = score.classify({"qid": q["id"], "variant": variant, "model": "s", "condition": "base", **naive})
        assert c["correct"] == (not info["affected"])
        assert c["trapped"] == info["affected"]
        careful = agent.solve(None, None, f"{dbs}/{variant}.duckdb", q["text"], "auto_profile",
                              scripted=scripted(with_repair(q["sql"], variant), ["fixed"], q["shape"]))
        assert score.classify({"qid": q["id"], "variant": variant, "model": "s", "condition": "auto_profile", **careful})["correct"]
