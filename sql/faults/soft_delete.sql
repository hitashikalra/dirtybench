-- Fault: soft_delete (schema)
-- Applied on top of the clean star schema.
ALTER TABLE fact_order_line ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE;
        INSERT INTO fact_order_line
        SELECT * REPLACE (order_id + 100000000 AS order_id, TRUE AS is_deleted)
        FROM fact_order_line WHERE (hash(order_id, 'del') % 1000000) / 1000000.0 < 0.10;
