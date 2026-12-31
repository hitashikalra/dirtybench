-- Fault: unit_drift (silent)
-- Applied on top of the clean star schema.
UPDATE fact_order_line
        SET gross_amount = gross_amount * 100, net_amount = net_amount * 100
        WHERE order_date >= DATE '1997-01-01';
