-- The 20 benchmark questions and their canonical SQL (written against the documented clean schema).

-- Q01 (scalar): What was total net revenue (sum of net_amount, in USD) for orders placed in 1995?
SELECT sum(net_amount) FROM fact_order_line WHERE year(order_date)=1995;

-- Q02 (map): What was total net revenue in USD for each customer market segment in 1996? Return segment -> revenue.
SELECT c.segment, sum(f.net_amount) FROM fact_order_line f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1996 GROUP BY 1;

-- Q03 (map): What was total net revenue in USD for each customer region in 1997? Return region -> revenue.
SELECT c.region, sum(f.net_amount) FROM fact_order_line f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1997 GROUP BY 1;

-- Q04 (scalar): What was the average order value in USD in 1994, where an order's value is the sum of net_amount over its lines?
SELECT avg(v) FROM (SELECT order_id, sum(net_amount) v FROM fact_order_line WHERE year(order_date)=1994 GROUP BY order_id);

-- Q05 (scalar): How many distinct customers placed at least one order in 1998?
SELECT count(DISTINCT customer_id) FROM fact_order_line WHERE year(order_date)=1998;

-- Q06 (scalar): How many order lines were placed in 1993?
SELECT count(*) FROM fact_order_line WHERE year(order_date)=1993;

-- Q07 (map): Who were the top 5 customers by total net revenue in USD across all years? Return customer_id -> revenue.
SELECT customer_id, sum(net_amount) r FROM fact_order_line GROUP BY 1 ORDER BY r DESC LIMIT 5;

-- Q08 (scalar): What was the average discount rate across order lines placed in 1996?
SELECT avg(discount) FROM fact_order_line WHERE year(order_date)=1996;

-- Q09 (map): What was total net revenue in USD for each month of Q1 1997? Return month (1, 2, 3) -> revenue.
SELECT month(order_date), sum(net_amount) FROM fact_order_line WHERE order_date >= DATE '1997-01-01' AND order_date < DATE '1997-04-01' GROUP BY 1;

-- Q10 (scalar): What share of 1995 net revenue (as a percentage, 0-100) came from customers in the AUTOMOBILE segment?
SELECT 100.0*sum(CASE WHEN c.segment='AUTOMOBILE' THEN f.net_amount END)/sum(f.net_amount) FROM fact_order_line f JOIN dim_customer c USING(customer_id) WHERE year(f.order_date)=1995;

-- Q11 (scalar): What total quantity of products from brand 'Brand#12' was ordered in 1996?
SELECT sum(f.quantity) FROM fact_order_line f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#12' AND year(f.order_date)=1996;

-- Q12 (scalar): By what percentage did total net revenue in USD grow from 1996 to 1997? (e.g. 5.0 means +5%)
SELECT 100.0*(sum(CASE WHEN year(order_date)=1997 THEN net_amount END) /sum(CASE WHEN year(order_date)=1996 THEN net_amount END)-1) FROM fact_order_line;

-- Q13 (scalar): What was the total discount given in USD in 1997, i.e. the sum of gross_amount * discount over order lines placed in 1997?
SELECT sum(gross_amount*discount) FROM fact_order_line WHERE year(order_date)=1997;

-- Q14 (scalar): How many distinct customers in the BUILDING market segment placed at least one order in 1995?
SELECT count(DISTINCT f.customer_id) FROM fact_order_line f JOIN dim_customer c USING(customer_id) WHERE c.segment='BUILDING' AND year(f.order_date)=1995;

-- Q15 (scalar): What was the average discount rate across order lines placed in 1997?
SELECT avg(discount) FROM fact_order_line WHERE year(order_date)=1997;

-- Q16 (scalar): What was total net revenue in USD from products of brand 'Brand#23' in 1994?
SELECT sum(f.net_amount) FROM fact_order_line f JOIN dim_product p USING(product_id) WHERE p.brand='Brand#23' AND year(f.order_date)=1994;

-- Q17 (scalar): How many distinct orders were placed in 1996?
SELECT count(DISTINCT order_id) FROM fact_order_line WHERE year(order_date)=1996;

-- Q18 (scalar): What was total net revenue in USD from order lines supplied by suppliers based in GERMANY in 1993?
SELECT sum(f.net_amount) FROM fact_order_line f JOIN dim_supplier s USING(supplier_id) WHERE s.nation='GERMANY' AND year(f.order_date)=1993;

-- Q19 (scalar): What was the average quantity per order line for orders placed in 1997?
SELECT avg(quantity) FROM fact_order_line WHERE year(order_date)=1997;

-- Q20 (scalar): How many customers are in the AUTOMOBILE market segment?
SELECT count(*) FROM dim_customer WHERE segment='AUTOMOBILE';
