-- Clean star schema built from the TPC-H parquet files in data/raw/ (DuckDB). Run from the repo root.
CREATE TABLE dim_customer AS
SELECT c_custkey AS customer_id, c_name AS customer_name, c_mktsegment AS segment,
       n_name AS nation, r_name AS region
FROM 'data/raw/customer.parquet' JOIN 'data/raw/nation.parquet' ON c_nationkey = n_nationkey
JOIN 'data/raw/region.parquet' ON n_regionkey = r_regionkey;

CREATE TABLE dim_product AS
SELECT p_partkey AS product_id, p_name AS product_name, p_brand AS brand,
       split_part(p_type, ' ', 3) AS material, p_size AS size
FROM 'data/raw/part.parquet';

CREATE TABLE dim_supplier AS
SELECT s_suppkey AS supplier_id, s_name AS supplier_name, n_name AS nation
FROM 'data/raw/supplier.parquet' JOIN 'data/raw/nation.parquet' ON s_nationkey = n_nationkey;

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
FROM 'data/raw/lineitem.parquet' JOIN 'data/raw/orders.parquet' ON l_orderkey = o_orderkey;
