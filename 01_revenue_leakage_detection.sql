/*
BUSINESS PROBLEM: Identify orders where the customer was charged, 
but the payment was not settled, indicating potential revenue leakage.

LOGIC: 
1. Pull all successful orders from the 'Orders' table.
2. Left join with 'Settlements' to find missing payments.
3. Use a Window Function to calculate the total leaked amount by region.

BUSINESS IMPACT: Helps recover lost revenue and identify payment processing issues.
*/

WITH SuccessfulOrders AS (
    SELECT 
        order_id,
        customer_id,
        order_date,
        total_order_value,
        region
    FROM orders
    WHERE status = 'Delivered'
),
PaymentStatus AS (
    SELECT 
        order_id,
        settlement_amount,
        settlement_date
    FROM settlements
)

SELECT 
    o.region,
    COUNT(o.order_id) AS missing_payment_count,
    SUM(o.total_order_value) AS total_leaked_value,
    ROUND(SUM(o.total_order_value) * 100.0 / SUM(SUM(o.total_order_value)) OVER(), 2) AS pct_of_total_leakage
FROM SuccessfulOrders o
LEFT JOIN PaymentStatus p ON o.order_id = p.order_id
WHERE p.settlement_amount IS NULL
GROUP BY o.region
ORDER BY total_leaked_value DESC;
