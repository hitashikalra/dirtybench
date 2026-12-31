-- Fault: scd2_history (schema)
-- Applied on top of the clean star schema.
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
