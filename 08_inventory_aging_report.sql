/*
BUSINESS PROBLEM: Identify inventory that has not moved in 90+ days 
to recommend markdowns and reduce storage costs.

LOGIC: Calculate days since last sale and identify capital tied up 
in dead stock, prioritized by total value at risk.

BUSINESS IMPACT: Reduces warehouse storage fees, frees up working capital, 
and informs pricing/discount strategies for slow-moving products.
*/

SELECT 
    product_id,
    category,
    current_stock_level,
    last_sale_date,
    unit_cost,
    (current_stock_level * unit_cost) AS capital_tied_up,
    DATEDIFF(CURRENT_DATE, last_sale_date) AS days_since_last_sale
FROM inventory
WHERE DATEDIFF(CURRENT_DATE, last_sale_date) > 90
  AND current_stock_level > 0
ORDER BY capital_tied_up DESC;
