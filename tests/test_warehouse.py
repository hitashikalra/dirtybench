"""The builder makes 9 warehouses and each fault does what the paper says it does."""
import duckdb, pytest
from questions import VARIANTS

CLEAN_FACT_ROWS = 120_515


def q(dbs, variant, sql):
    con = duckdb.connect(f"{dbs}/{variant}.duckdb", read_only=True)
    try:
        return con.execute(sql).fetchall()
    finally:
        con.close()


@pytest.mark.parametrize("variant", VARIANTS)
def test_every_warehouse_builds(dbs, variant):
    tables = {t for (t,) in q(dbs, variant, "SELECT table_name FROM information_schema.tables")}
    assert {"fact_order_line", "dim_customer", "dim_product", "dim_supplier"} <= tables


def test_clean_warehouse(dbs):
    assert q(dbs, "clean", "SELECT count(*) FROM fact_order_line")[0][0] == CLEAN_FACT_ROWS
    dup = q(dbs, "clean", "SELECT count(*) FROM (SELECT order_id, line_number FROM fact_order_line GROUP BY ALL HAVING count(*) > 1)")
    assert dup[0][0] == 0
    years = q(dbs, "clean", "SELECT min(year(order_date)), max(year(order_date)) FROM fact_order_line")[0]
    assert years == (1992, 1998)
    assert q(dbs, "clean", "SELECT max(discount) FROM fact_order_line")[0][0] <= 0.10


def test_duplicate_load_repeats_june_only(dbs):
    rows = q(dbs, "duplicate_load", "SELECT DISTINCT month(order_date) FROM (SELECT order_id, line_number, any_value(order_date) order_date FROM fact_order_line GROUP BY ALL HAVING count(*) > 1)")
    assert [r[0] for r in rows] == [6]


def test_unit_drift_is_100x_from_1997(dbs):
    clean = dict(q(dbs, "clean", "SELECT year(order_date), avg(net_amount) FROM fact_order_line GROUP BY 1"))
    drift = dict(q(dbs, "unit_drift", "SELECT year(order_date), avg(net_amount) FROM fact_order_line GROUP BY 1"))
    assert drift[1996] == pytest.approx(clean[1996])
    assert drift[1997] == pytest.approx(100 * clean[1997], rel=1e-6)


def test_discount_scale_from_mid_1996(dbs):
    assert q(dbs, "discount_scale", "SELECT max(discount) FROM fact_order_line WHERE order_date < DATE '1996-07-01'")[0][0] <= 0.10
    assert q(dbs, "discount_scale", "SELECT max(discount) FROM fact_order_line WHERE order_date >= DATE '1996-07-01'")[0][0] > 1


def test_scd2_has_history_and_one_current_row(dbs):
    assert q(dbs, "scd2_history", "SELECT count(*) FROM dim_customer WHERE NOT is_current")[0][0] > 0
    assert q(dbs, "scd2_history", "SELECT max(c) FROM (SELECT count(*) c FROM dim_customer WHERE is_current GROUP BY customer_id)")[0][0] == 1


def test_soft_delete_adds_flagged_rows_only(dbs):
    live = q(dbs, "soft_delete", "SELECT count(*) FROM fact_order_line WHERE NOT is_deleted")[0][0]
    assert live == CLEAN_FACT_ROWS
    assert q(dbs, "soft_delete", "SELECT count(*) FROM fact_order_line WHERE is_deleted")[0][0] > 0


def test_currency_mix_only_europe_in_eur(dbs):
    rows = q(dbs, "currency_mix", "SELECT DISTINCT c.region FROM fact_order_line f JOIN dim_customer c USING(customer_id) WHERE f.currency_code = 'EUR'")
    assert [r[0] for r in rows] == ["EUROPE"]
    assert q(dbs, "currency_mix", "SELECT count(*) FROM fx_rate")[0][0] == 7


def test_test_accounts(dbs):
    assert q(dbs, "test_accounts", "SELECT count(*) FROM dim_customer WHERE segment = 'INTERNAL_TEST'")[0][0] == 40
    assert q(dbs, "test_accounts", "SELECT count(*) FROM fact_order_line WHERE customer_id >= 900000")[0][0] > 0


def test_combined_has_every_fault_signal(dbs):
    cols = {c for (c,) in q(dbs, "combined", "SELECT column_name FROM information_schema.columns")}
    assert {"is_current", "is_deleted", "currency_code"} <= cols
    assert q(dbs, "combined", "SELECT count(*) FROM dim_customer WHERE segment = 'INTERNAL_TEST'")[0][0] == 40
