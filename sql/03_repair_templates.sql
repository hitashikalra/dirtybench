-- Fault-specific repairs a careful analyst would apply. {src} is the table (or previous repair) being fixed.
-- For the combined variant the fact-table repairs are chained in the order listed.

-- fact_order_line / duplicate_load
SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM {src}) WHERE rn=1;

-- fact_order_line / soft_delete
SELECT * FROM {src} WHERE NOT is_deleted;

-- fact_order_line / test_accounts
SELECT * FROM {src} WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST');

-- fact_order_line / unit_drift
SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM {src};

-- fact_order_line / currency_mix
SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM {src} f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code;

-- fact_order_line / discount_scale
SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM {src};

-- dim_customer / scd2_history
SELECT * FROM {src} WHERE is_current;

-- dim_customer / test_accounts
SELECT * FROM {src} WHERE segment <> 'INTERNAL_TEST';
