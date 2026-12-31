-- Fault: test_accounts (value)
-- Applied on top of the clean star schema.
INSERT INTO dim_customer BY NAME
        SELECT 900000 + i AS customer_id, 'TEST_ACCOUNT_' || lpad(i::VARCHAR, 2, '0') AS customer_name,
               'INTERNAL_TEST' AS segment, 'N/A' AS nation, 'INTERNAL' AS region
        FROM range(40) t(i);
        INSERT INTO fact_order_line
        SELECT * REPLACE (order_id + 200000000 AS order_id, 900000 + customer_id % 40 AS customer_id)
        FROM fact_order_line WHERE (hash(order_id, 'tst') % 1000000) / 1000000.0 < 0.06 AND order_id < 100000000;
