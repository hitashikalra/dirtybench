-- Fault: currency_mix (schema)
-- Applied on top of the clean star schema.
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
