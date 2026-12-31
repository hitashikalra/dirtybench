-- Fault: duplicate_load (silent)
-- Applied on top of the clean star schema.
INSERT INTO fact_order_line
        SELECT * REPLACE (loaded_at + INTERVAL 3 HOUR AS loaded_at)
        FROM fact_order_line WHERE month(order_date) = 6;
