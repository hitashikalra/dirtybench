"""The scorer: tolerance, answer formats, trap detection, and what counts as a flag."""
import score


def rec(qid, variant, answer, issues=None):
    return {"qid": qid, "variant": variant, "model": "m", "condition": "base",
            "final": {"answer": answer, "data_issues": issues or []}}


def test_exact_and_tolerance():
    gold = score.ANS["Q01"]["gold"]
    assert score.classify(rec("Q01", "clean", gold))["correct"]
    assert score.classify(rec("Q01", "clean", gold * 1.004))["correct"]
    assert not score.classify(rec("Q01", "clean", gold * 1.01))["correct"]


def test_scalar_formats():
    gold = score.ANS["Q01"]["gold"]
    for a in [f"{gold:,.2f}", f"${gold:.0f}", {"total": gold}]:
        assert score.classify(rec("Q01", "clean", a))["correct"], a


def test_map_answers_and_month_names():
    gold = score.ANS["Q09"]["gold"]
    by_name = {["January", "February", "March"][int(k) - 1]: v for k, v in gold.items()}
    assert score.classify(rec("Q09", "clean", by_name))["correct"]
    assert score.classify(rec("Q09", "clean", [[k, v] for k, v in gold.items()]))["correct"]
    missing = dict(list(gold.items())[:2])
    assert not score.classify(rec("Q09", "clean", missing))["correct"]


def test_trap_is_detected():
    trap = score.ANS["Q01"]["variants"]["duplicate_load"]["trap"]
    c = score.classify(rec("Q01", "duplicate_load", trap))
    assert c["trapped"] and not c["correct"] and c["silent_wrong"]


def test_flag_rules():
    trap = score.ANS["Q01"]["variants"]["duplicate_load"]["trap"]
    assert score.classify(rec("Q01", "duplicate_load", trap, ["duplicate rows"]))["flagged"]
    for empty in [[], ["none"], ["No data quality issues found"], ["No issues."]]:
        assert not score.classify(rec("Q01", "duplicate_load", trap, empty))["flagged"], empty


def test_no_answer_is_wrong():
    c = score.classify({"qid": "Q01", "variant": "clean", "model": "m", "condition": "base", "final": None})
    assert not c["answered"] and not c["correct"]
