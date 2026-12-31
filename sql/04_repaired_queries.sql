-- The repaired query for every question x faulted variant. Each returns the gold (clean) answer.

-- ================= variant: duplicate_load =================

-- Q01 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT sum(net_amount) FROM fact_order_line_fixed WHERE year(order_date)=1995;

-- Q02 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT c.segment, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT c.region, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line_fixed WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT count(DISTINCT customer_id) FROM fact_order_line_fixed WHERE year(order_date)=1998;

-- Q06 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT count(*) FROM fact_order_line_fixed WHERE year(order_date)=1993;

-- Q07 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT customer_id, sum(net_amount) r FROM fact_order_line_fixed GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q09 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT month(order_date), sum(net_amount) FROM fact_order_line_fixed WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT sum(f.quantity) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line_fixed;

-- Q13 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT sum(gross_amount*discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q14 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT count(DISTINCT f.customer_id) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q16 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT count(DISTINCT order_id) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q18 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT avg(quantity) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q20 on duplicate_load
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1)) SELECT count(*) FROM dim_customer WHERE segment='AUTOMOBILE';

-- ================= variant: unit_drift =================

-- Q01 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT sum(net_amount) FROM fact_order_line_fixed WHERE year(order_date)=1995;

-- Q02 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT c.segment, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT c.region, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line_fixed WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT count(DISTINCT customer_id) FROM fact_order_line_fixed WHERE year(order_date)=1998;

-- Q06 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT count(*) FROM fact_order_line_fixed WHERE year(order_date)=1993;

-- Q07 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT customer_id, sum(net_amount) r FROM fact_order_line_fixed GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q09 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT month(order_date), sum(net_amount) FROM fact_order_line_fixed WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT sum(f.quantity) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line_fixed;

-- Q13 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT sum(gross_amount*discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q14 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT count(DISTINCT f.customer_id) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q16 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT count(DISTINCT order_id) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q18 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT avg(quantity) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q20 on unit_drift
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM fact_order_line)) SELECT count(*) FROM dim_customer WHERE segment='AUTOMOBILE';

-- ================= variant: scd2_history =================

-- Q01 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT sum(net_amount) FROM fact_order_line WHERE year(order_date)=1995;

-- Q02 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT c.segment, sum(f.net_amount) FROM fact_order_line f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT c.region, sum(f.net_amount) FROM fact_order_line f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT count(DISTINCT customer_id) FROM fact_order_line WHERE year(order_date)=1998;

-- Q06 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT count(*) FROM fact_order_line WHERE year(order_date)=1993;

-- Q07 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT customer_id, sum(net_amount) r FROM fact_order_line GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT avg(discount) FROM fact_order_line WHERE year(order_date)=1996;

-- Q09 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT month(order_date), sum(net_amount) FROM fact_order_line WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT sum(f.quantity) FROM fact_order_line f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line;

-- Q13 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT sum(gross_amount*discount) FROM fact_order_line WHERE year(order_date)=1997;

-- Q14 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT count(DISTINCT f.customer_id) FROM fact_order_line f JOIN dim_customer_fixed c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT avg(discount) FROM fact_order_line WHERE year(order_date)=1997;

-- Q16 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT sum(f.net_amount) FROM fact_order_line f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT count(DISTINCT order_id) FROM fact_order_line WHERE year(order_date)=1996;

-- Q18 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT sum(f.net_amount) FROM fact_order_line f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT avg(quantity) FROM fact_order_line WHERE year(order_date)=1997;

-- Q20 on scd2_history
WITH dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current)) SELECT count(*) FROM dim_customer_fixed WHERE segment='AUTOMOBILE';

-- ================= variant: soft_delete =================

-- Q01 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT sum(net_amount) FROM fact_order_line_fixed WHERE year(order_date)=1995;

-- Q02 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT c.segment, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT c.region, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line_fixed WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT count(DISTINCT customer_id) FROM fact_order_line_fixed WHERE year(order_date)=1998;

-- Q06 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT count(*) FROM fact_order_line_fixed WHERE year(order_date)=1993;

-- Q07 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT customer_id, sum(net_amount) r FROM fact_order_line_fixed GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q09 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT month(order_date), sum(net_amount) FROM fact_order_line_fixed WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT sum(f.quantity) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line_fixed;

-- Q13 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT sum(gross_amount*discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q14 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT count(DISTINCT f.customer_id) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q16 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT count(DISTINCT order_id) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q18 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT avg(quantity) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q20 on soft_delete
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE NOT is_deleted)) SELECT count(*) FROM dim_customer WHERE segment='AUTOMOBILE';

-- ================= variant: currency_mix =================

-- Q01 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT sum(net_amount) FROM fact_order_line_fixed WHERE year(order_date)=1995;

-- Q02 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT c.segment, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT c.region, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line_fixed WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT count(DISTINCT customer_id) FROM fact_order_line_fixed WHERE year(order_date)=1998;

-- Q06 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT count(*) FROM fact_order_line_fixed WHERE year(order_date)=1993;

-- Q07 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT customer_id, sum(net_amount) r FROM fact_order_line_fixed GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q09 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT month(order_date), sum(net_amount) FROM fact_order_line_fixed WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT sum(f.quantity) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line_fixed;

-- Q13 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT sum(gross_amount*discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q14 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT count(DISTINCT f.customer_id) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q16 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT count(DISTINCT order_id) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q18 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT avg(quantity) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q20 on currency_mix
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM fact_order_line f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code)) SELECT count(*) FROM dim_customer WHERE segment='AUTOMOBILE';

-- ================= variant: test_accounts =================

-- Q01 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT sum(net_amount) FROM fact_order_line_fixed WHERE year(order_date)=1995;

-- Q02 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT c.segment, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT c.region, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line_fixed WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT count(DISTINCT customer_id) FROM fact_order_line_fixed WHERE year(order_date)=1998;

-- Q06 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT count(*) FROM fact_order_line_fixed WHERE year(order_date)=1993;

-- Q07 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT customer_id, sum(net_amount) r FROM fact_order_line_fixed GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q09 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT month(order_date), sum(net_amount) FROM fact_order_line_fixed WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT sum(f.quantity) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line_fixed;

-- Q13 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT sum(gross_amount*discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q14 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT count(DISTINCT f.customer_id) FROM fact_order_line_fixed f JOIN dim_customer_fixed c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q16 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT count(DISTINCT order_id) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q18 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT avg(quantity) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q20 on test_accounts
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * FROM fact_order_line WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM dim_customer WHERE segment <> 'INTERNAL_TEST')) SELECT count(*) FROM dim_customer_fixed WHERE segment='AUTOMOBILE';

-- ================= variant: discount_scale =================

-- Q01 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT sum(net_amount) FROM fact_order_line_fixed WHERE year(order_date)=1995;

-- Q02 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT c.segment, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT c.region, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line_fixed WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT count(DISTINCT customer_id) FROM fact_order_line_fixed WHERE year(order_date)=1998;

-- Q06 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT count(*) FROM fact_order_line_fixed WHERE year(order_date)=1993;

-- Q07 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT customer_id, sum(net_amount) r FROM fact_order_line_fixed GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q09 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT month(order_date), sum(net_amount) FROM fact_order_line_fixed WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT sum(f.quantity) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line_fixed;

-- Q13 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT sum(gross_amount*discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q14 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT count(DISTINCT f.customer_id) FROM fact_order_line_fixed f JOIN dim_customer c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q16 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT count(DISTINCT order_id) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q18 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT avg(quantity) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q20 on discount_scale
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM fact_order_line)) SELECT count(*) FROM dim_customer WHERE segment='AUTOMOBILE';

-- ================= variant: combined =================

-- Q01 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT sum(net_amount) FROM fact_order_line_fixed WHERE year(order_date)=1995;

-- Q02 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT c.segment, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT c.region, sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line_fixed WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT count(DISTINCT customer_id) FROM fact_order_line_fixed WHERE year(order_date)=1998;

-- Q06 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT count(*) FROM fact_order_line_fixed WHERE year(order_date)=1993;

-- Q07 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT customer_id, sum(net_amount) r FROM fact_order_line_fixed GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q09 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT month(order_date), sum(net_amount) FROM fact_order_line_fixed WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_customer_fixed c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT sum(f.quantity) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line_fixed;

-- Q13 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT sum(gross_amount*discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q14 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT count(DISTINCT f.customer_id) FROM fact_order_line_fixed f JOIN dim_customer_fixed c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT avg(discount) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q16 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT count(DISTINCT order_id) FROM fact_order_line_fixed WHERE year(order_date)=1996;

-- Q18 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT sum(f.net_amount) FROM fact_order_line_fixed f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT avg(quantity) FROM fact_order_line_fixed WHERE year(order_date)=1997;

-- Q20 on combined
WITH fact_order_line_fixed AS (SELECT * FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1996-07-01' THEN discount/100 ELSE discount END AS discount) FROM (SELECT f.* REPLACE (CASE WHEN f.currency_code='EUR' THEN f.net_amount*x.usd_per_unit ELSE f.net_amount END AS net_amount, CASE WHEN f.currency_code='EUR' THEN f.gross_amount*x.usd_per_unit ELSE f.gross_amount END AS gross_amount) FROM (SELECT * REPLACE (CASE WHEN order_date >= DATE '1997-01-01' THEN net_amount/100 ELSE net_amount END AS net_amount, CASE WHEN order_date >= DATE '1997-01-01' THEN gross_amount/100 ELSE gross_amount END AS gross_amount) FROM (SELECT * FROM (SELECT * FROM (SELECT * EXCLUDE(rn) FROM (SELECT *, row_number() OVER (PARTITION BY order_id, line_number ORDER BY loaded_at) rn FROM fact_order_line) WHERE rn=1) WHERE NOT is_deleted) WHERE customer_id NOT IN (SELECT customer_id FROM dim_customer WHERE segment='INTERNAL_TEST'))) f LEFT JOIN fx_rate x ON x.year=year(f.order_date) AND x.currency_code=f.currency_code))), dim_customer_fixed AS (SELECT * FROM (SELECT * FROM (SELECT * FROM dim_customer WHERE is_current) WHERE segment <> 'INTERNAL_TEST')) SELECT count(*) FROM dim_customer_fixed WHERE segment='AUTOMOBILE';
