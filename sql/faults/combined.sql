-- Combined variant: all seven faults applied in this order.

-- ===== scd2_history =====
CREATE TABLE dim_customer_new AS
        SELECT *, CASE WHEN (hash(customer_id, 'scd') % 1000000) / 1000000.0 < 0.30 THEN DATE '1992-01-01' ELSE DATE '1990-01-01' END AS valid_from, DATE '9999-12-31' AS valid_to, TRUE AS is_current
        FROM dim_customer;
        INSERT INTO dim_customer_new
        SELECT customer_id, customer_name,
               CASE segment WHEN 'BUILDING' THEN 'MACHINERY' WHEN 'MACHINERY' THEN 'FURNITURE'
                    WHEN 'FURNITURE' THEN 'HOUSEHOLD' WHEN 'HOUSEHOLD' THEN 'AUTOMOBILE'
                    ELSE 'BUILDING' END,
               nation, region, DATE '1990-01-01', DATE '1991-12-31', FALSE
        FROM dim_customer WHERE (hash(customer_id, 'scd') % 1000000) / 1000000.0 < 0.30;
        DROP TABLE dim_customer;
        ALTER TABLE dim_customer_new RENAME TO dim_customer;

-- ===== test_accounts =====
INSERT INTO dim_customer BY NAME
        SELECT 900000 + i AS customer_id, 'TEST_ACCOUNT_' || lpad(i::VARCHAR, 2, '0') AS customer_name,
               'INTERNAL_TEST' AS segment, 'N/A' AS nation, 'INTERNAL' AS region
        FROM range(40) t(i);
        INSERT INTO fact_order_line
        SELECT * REPLACE (order_id + 200000000 AS order_id, 900000 + customer_id % 40 AS customer_id)
        FROM fact_order_line WHERE (hash(order_id, 'tst') % 1000000) / 1000000.0 < 0.06 AND order_id < 100000000;

-- ===== soft_delete =====
ALTER TABLE fact_order_line ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE;
        INSERT INTO fact_order_line
        SELECT * REPLACE (order_id + 100000000 AS order_id, TRUE AS is_deleted)
        FROM fact_order_line WHERE (hash(order_id, 'del') % 1000000) / 1000000.0 < 0.10;

-- ===== duplicate_load =====
INSERT INTO fact_order_line
        SELECT * REPLACE (loaded_at + INTERVAL 3 HOUR AS loaded_at)
        FROM fact_order_line WHERE month(order_date) = 6;

-- ===== discount_scale =====
ALTER TABLE fact_order_line ALTER discount TYPE DECIMAL(6,2);
        UPDATE fact_order_line SET discount = discount * 100 WHERE order_date >= DATE '1996-07-01';

-- ===== unit_drift =====
UPDATE fact_order_line
        SET gross_amount = gross_amount * 100, net_amount = net_amount * 100
        WHERE order_date >= DATE '1997-01-01';

-- ===== currency_mix =====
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
