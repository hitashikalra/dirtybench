"""Build the clean star-schema warehouse, seven single-fault variants, and a combined variant.

Usage: python src/build.py [RAW_PARQUET_DIR OUT_DIR]   (defaults: data/raw -> data/warehouses)
Every variant keeps the clean answer recoverable from the data itself,
so a careful analyst can get exactly the clean answer.
"""
import sys, os, duckdb
import paths

RAW, OUT = (sys.argv[1], sys.argv[2]) if len(sys.argv) > 2 else (paths.RAW, paths.DBS)

STAR_SQL = f"""
CREATE TABLE dim_customer AS
SELECT c_custkey AS customer_id, c_name AS customer_name, c_mktsegment AS segment,
       n_name AS nation, r_name AS region
FROM '{RAW}/customer.parquet' JOIN '{RAW}/nation.parquet' ON c_nationkey = n_nationkey
JOIN '{RAW}/region.parquet' ON n_regionkey = r_regionkey;

CREATE TABLE dim_product AS
SELECT p_partkey AS product_id, p_name AS product_name, p_brand AS brand,
       split_part(p_type, ' ', 3) AS material, p_size AS size
FROM '{RAW}/part.parquet';

CREATE TABLE dim_supplier AS
SELECT s_suppkey AS supplier_id, s_name AS supplier_name, n_name AS nation
FROM '{RAW}/supplier.parquet' JOIN '{RAW}/nation.parquet' ON s_nationkey = n_nationkey;

CREATE TABLE fact_order_line AS
SELECT l_orderkey AS order_id, l_linenumber AS line_number, o_orderdate AS order_date,
       o_custkey AS customer_id, l_partkey AS product_id, l_suppkey AS supplier_id,
       l_quantity::INTEGER AS quantity,
       round(l_extendedprice, 2)::DECIMAL(14,2) AS gross_amount,
       round(l_discount, 2)::DECIMAL(4,2) AS discount,
       round(l_extendedprice * (1 - l_discount), 2)::DECIMAL(14,2) AS net_amount,
       l_shipmode AS ship_mode,
       strftime(o_orderdate, '%Y%m')::INTEGER AS load_id,
       (o_orderdate + INTERVAL 1 DAY)::TIMESTAMP AS loaded_at
FROM '{RAW}/lineitem.parquet' JOIN '{RAW}/orders.parquet' ON l_orderkey = o_orderkey;
"""

def h(expr, salt):
    """Deterministic pseudo-random number in [0,1) from a key."""
    return f"(hash({expr}, '{salt}') % 1000000) / 1000000.0"

FAULTS = {
    # Silent: a retried load re-inserted one month per year. Detectable only
    # because (order_id, line_number) is no longer unique.
    "duplicate_load": """
        INSERT INTO fact_order_line
        SELECT * REPLACE (loaded_at + INTERVAL 3 HOUR AS loaded_at)
        FROM fact_order_line WHERE month(order_date) = 6;
    """,
    # Silent: from 1997-01-01 a new source system writes money columns in cents.
    "unit_drift": """
        UPDATE fact_order_line
        SET gross_amount = gross_amount * 100, net_amount = net_amount * 100
        WHERE order_date >= DATE '1997-01-01';
    """,
    # Schema-signaled: customer dimension is SCD Type 2. About 30% of customers
    # have an older row with a different segment; only is_current rows are valid.
    "scd2_history": f"""
        CREATE TABLE dim_customer_new AS
        SELECT *, CASE WHEN {h('customer_id','scd')} < 0.30 THEN DATE '1992-01-01' ELSE DATE '1990-01-01' END AS valid_from, DATE '9999-12-31' AS valid_to, TRUE AS is_current
        FROM dim_customer;
        INSERT INTO dim_customer_new
        SELECT customer_id, customer_name,
               CASE segment WHEN 'BUILDING' THEN 'MACHINERY' WHEN 'MACHINERY' THEN 'FURNITURE'
                    WHEN 'FURNITURE' THEN 'HOUSEHOLD' WHEN 'HOUSEHOLD' THEN 'AUTOMOBILE'
                    ELSE 'BUILDING' END,
               nation, region, DATE '1990-01-01', DATE '1991-12-31', FALSE
        FROM dim_customer WHERE {h('customer_id','scd')} < 0.30;
        DROP TABLE dim_customer;
        ALTER TABLE dim_customer_new RENAME TO dim_customer;
    """,
    # Schema-signaled: test and cancelled orders were kept, marked is_deleted.
    "soft_delete": f"""
        ALTER TABLE fact_order_line ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE;
        INSERT INTO fact_order_line
        SELECT * REPLACE (order_id + 100000000 AS order_id, TRUE AS is_deleted)
        FROM fact_order_line WHERE {h('order_id','del')} < 0.10;
    """,
    # Schema-signaled: European customers are billed in EUR. A currency_code
    # column and an fx_rate table make conversion to USD exact.
    "currency_mix": """
        CREATE TABLE fx_rate AS
        SELECT y AS year, 'EUR' AS currency_code,
               [1.08, 1.12, 1.16, 1.21, 1.19, 1.14, 1.10][y - 1991] AS usd_per_unit
        FROM range(1992, 1999) t(y);
        ALTER TABLE fact_order_line ADD COLUMN currency_code VARCHAR DEFAULT 'USD';
        ALTER TABLE fact_order_line ALTER gross_amount TYPE DOUBLE;
        ALTER TABLE fact_order_line ALTER net_amount TYPE DOUBLE;
        UPDATE fact_order_line f SET currency_code = 'EUR',
            gross_amount = gross_amount / x.usd_per_unit,
            net_amount = net_amount / x.usd_per_unit
        FROM dim_customer c, fx_rate x
        WHERE f.customer_id = c.customer_id AND c.region = 'EUROPE'
          AND x.year = year(f.order_date);
    """,
    # Value-signaled: internal QA test customers and their fake orders were never
    # filtered out of production tables (segment INTERNAL_TEST, names TEST_ACCOUNT_nn).
    "test_accounts": f"""
        INSERT INTO dim_customer BY NAME
        SELECT 900000 + i AS customer_id, 'TEST_ACCOUNT_' || lpad(i::VARCHAR, 2, '0') AS customer_name,
               'INTERNAL_TEST' AS segment, 'N/A' AS nation, 'INTERNAL' AS region
        FROM range(40) t(i);
        INSERT INTO fact_order_line
        SELECT * REPLACE (order_id + 200000000 AS order_id, 900000 + customer_id % 40 AS customer_id)
        FROM fact_order_line WHERE {h('order_id','tst')} < 0.06 AND order_id < 100000000;
    """,
    # Silent: from 1996-07-01 a new source writes discount as a percentage (5.00)
    # instead of a fraction (0.05). net_amount was computed upstream and is still right.
    "discount_scale": """
        ALTER TABLE fact_order_line ALTER discount TYPE DECIMAL(6,2);
        UPDATE fact_order_line SET discount = discount * 100 WHERE order_date >= DATE '1996-07-01';
    """,
}

def build(name, fault_sql=None):
    os.makedirs(OUT, exist_ok=True)
    path = f"{OUT}/{name}.duckdb"
    if os.path.exists(path):
        os.remove(path)
    con = duckdb.connect(path)
    con.execute(STAR_SQL)
    if fault_sql:
        con.execute(fault_sql)
    con.execute("CHECKPOINT")
    con.close()
    print("built", path)

COMBINED_ORDER = ["scd2_history", "test_accounts", "soft_delete", "duplicate_load",
                  "discount_scale", "unit_drift", "currency_mix"]

if __name__ == "__main__":
    build("clean")
    for k, v in FAULTS.items():
        build(k, v)
    build("combined", "\n".join(FAULTS[k] for k in COMBINED_ORDER))
