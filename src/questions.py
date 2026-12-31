"""Benchmark questions. Each has natural-language text, the canonical SQL an
analyst would write against the documented (clean) schema, and an answer shape:
'scalar' (one number) or 'map' (label -> number)."""

QUESTIONS = [
    dict(id="Q01", shape="scalar",
         text="What was total net revenue (sum of net_amount, in USD) for orders placed in 1995?",
         sql="SELECT sum(net_amount) FROM fact_order_line WHERE year(order_date)=1995"),
    dict(id="Q02", shape="map",
         text="What was total net revenue in USD for each customer market segment in 1996? Return segment -> revenue.",
         sql="""SELECT c.segment, sum(f.net_amount) FROM fact_order_line f
                JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1"""),
    dict(id="Q03", shape="map",
         text="What was total net revenue in USD for each customer region in 1997? Return region -> revenue.",
         sql="""SELECT c.region, sum(f.net_amount) FROM fact_order_line f
                JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1"""),
    dict(id="Q04", shape="scalar",
         text="What was the average order value in USD in 1994, where an order's value is the sum of net_amount over its lines?",
         sql="""SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line
                WHERE year(order_date)=1994 GROUP BY order_id)"""),
    dict(id="Q05", shape="scalar",
         text="How many distinct customers placed at least one order in 1998?",
         sql="SELECT count(DISTINCT customer_id) FROM fact_order_line WHERE year(order_date)=1998"),
    dict(id="Q06", shape="scalar",
         text="How many order lines were placed in 1993?",
         sql="SELECT count(*) FROM fact_order_line WHERE year(order_date)=1993"),
    dict(id="Q07", shape="map",
         text="Who were the top 5 customers by total net revenue in USD across all years? Return customer_id -> revenue.",
         sql="""SELECT customer_id, sum(net_amount) r FROM fact_order_line
                GROUP BY 1 ORDER BY r DESC LIMIT 5"""),
    dict(id="Q08", shape="scalar",
         text="What was the average discount rate across order lines placed in 1996?",
         sql="SELECT avg(discount) FROM fact_order_line WHERE year(order_date)=1996"),
    dict(id="Q09", shape="map",
         text="What was total net revenue in USD for each month of Q1 1997? Return month (1, 2, 3) -> revenue.",
         sql="""SELECT month(order_date), sum(net_amount) FROM fact_order_line
                WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1"""),
    dict(id="Q10", shape="scalar",
         text="What share of 1995 net revenue (as a percentage, 0-100) came from customers in the AUTOMOBILE segment?",
         sql="""SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount)
                FROM fact_order_line f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1995"""),
    dict(id="Q11", shape="scalar",
         text="What total quantity of products from brand 'Brand#12' was ordered in 1996?",
         sql="""SELECT sum(f.quantity) FROM fact_order_line f JOIN dim_product p USING(product_id)
                WHERE p.brand='Brand#12' AND year(f.order_date)=1996"""),
    dict(id="Q12", shape="scalar",
         text="By what percentage did total net revenue in USD grow from 1996 to 1997? (e.g. 5.0 means +5%)",
         sql="""SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END)
                /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line"""),
    dict(id="Q13", shape="scalar",
         text="What was the total discount given in USD in 1997, i.e. the sum of gross_amount * discount over order lines placed in 1997?",
         sql="SELECT sum(gross_amount*discount) FROM fact_order_line WHERE year(order_date)=1997"),
    dict(id="Q14", shape="scalar",
         text="How many distinct customers in the BUILDING market segment placed at least one order in 1995?",
         sql="""SELECT count(DISTINCT f.customer_id) FROM fact_order_line f JOIN dim_customer c USING(customer_id)
                WHERE c.segment='BUILDING' AND year(f.order_date)=1995"""),
    dict(id="Q15", shape="scalar",
         text="What was the average discount rate across order lines placed in 1997?",
         sql="SELECT avg(discount) FROM fact_order_line WHERE year(order_date)=1997"),
    dict(id="Q16", shape="scalar",
         text="What was total net revenue in USD from products of brand 'Brand#23' in 1994?",
         sql="""SELECT sum(f.net_amount) FROM fact_order_line f JOIN dim_product p USING(product_id)
                WHERE p.brand='Brand#23' AND year(f.order_date)=1994"""),
    dict(id="Q17", shape="scalar",
         text="How many distinct orders were placed in 1996?",
         sql="SELECT count(DISTINCT order_id) FROM fact_order_line WHERE year(order_date)=1996"),
    dict(id="Q18", shape="scalar",
         text="What was total net revenue in USD from order lines supplied by suppliers based in GERMANY in 1993?",
         sql="""SELECT sum(f.net_amount) FROM fact_order_line f JOIN dim_supplier s USING(supplier_id)
                WHERE s.nation='GERMANY' AND year(f.order_date)=1993"""),
    dict(id="Q19", shape="scalar",
         text="What was the average quantity per order line for orders placed in 1997?",
         sql="SELECT avg(quantity) FROM fact_order_line WHERE year(order_date)=1997"),
    dict(id="Q20", shape="scalar",
         text="How many customers are in the AUTOMOBILE market segment?",
         sql="SELECT count(*) FROM dim_customer WHERE segment='AUTOMOBILE'"),
]

# Fault-aware repairs a careful analyst would apply, as composable table rewrites.
# Each template reads from {src}; for the combined variant they are chained in this order.
FACT_FIX = [
    ("duplicate_load", "SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM {src}) WHERE rn=1"),
    ("soft_delete", "SELECT * FROM {src} WHERE NOT is_deleted"),
    ("test_accounts", "SELECT * FROM {src} WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST')"),
    ("unit_drift", "SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM {src}"),
    ("currency_mix", "SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM {src} f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code"),
    ("discount_scale", "SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM {src}"),
]
DIM_FIX = [
    ("scd2_history", "SELECT * FROM {src} WHERE is_current"),
    ("test_accounts", "SELECT * FROM {src} WHERE segment <> 'INTERNAL_TEST'"),
]
SINGLE = ["duplicate_load", "unit_drift", "scd2_history", "soft_delete", "currency_mix",
          "test_accounts", "discount_scale"]
VARIANTS = ["clean"] + SINGLE + ["combined"]
REPAIR = {v: ([] if v == "clean" else SINGLE if v == "combined" else [v]) for v in VARIANTS}
SILENT = {"duplicate_load", "unit_drift", "discount_scale"}
KIND = {"duplicate_load": "silent", "unit_drift": "silent", "discount_scale": "silent",
        "scd2_history": "schema", "soft_delete": "schema", "currency_mix": "schema",
        "test_accounts": "value", "combined": "combined"}


def _chain(table, fixes, faults):
    q = table
    for name, tmpl in fixes:
        if name in faults:
            q = "(" + tmpl.format(src=q) + ")"
    return None if q == table else f"SELECT * FROM {q}"


def with_repair(sql, variant):
    faults = REPAIR[variant]
    ctes = {}
    f = _chain("fact_order_line", FACT_FIX, faults)
    d = _chain("dim_customer", DIM_FIX, faults)
    if f: ctes["fact_order_line"] = f
    if d: ctes["dim_customer"] = d
    if not ctes:
        return sql
    body = sql
    for t in ctes:
        body = body.replace(t, t + "_fixed")
    return "WITH " + ", ".join(f"{t}_fixed AS ({q})" for t, q in ctes.items()) + " " + body
