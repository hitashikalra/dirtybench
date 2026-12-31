-- Fault: discount_scale (silent)
-- Applied on top of the clean star schema.
ALTER TABLE fact_order_line ALTER discount TYPE DECIMAL(6,2);
        UPDATE fact_order_line SET discount = discount * 100 WHERE order_date >= DATE '1996-07-01';
