/*
BUSINESS PROBLEM: Calculate the "Return Rate" per product category to 
identify which categories are costing the most in customer refunds and 
concessions, impacting profit margins.

LOGIC:
1. Calculate total orders and total returns by product category.
2. Compute return rate and total concession costs (refunds + credits).
3. Use CASE WHEN to categorize risk levels (High/Medium/Low return rate).
4. Rank categories by financial impact.

BUSINESS IMPACT: Identifies product quality issues, informs inventory decisions, 
and helps prioritize vendor negotiations.
*/

WITH CategoryOrderMetrics AS (
    SELECT 
        p.category,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(o.order_value) AS total_revenue
    FROM orders o
    INNER JOIN products p ON o.product_id = p.product_id
    WHERE o.order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
    GROUP BY p.category
),
CategoryReturnMetrics AS (
    SELECT 
        p.category,
        COUNT(DISTINCT r.return_id) AS total_returns,
        SUM(r.refund_amount) AS total_refunds,
        SUM(r.customer_credit_issued) AS total_credits
    FROM returns r
    INNER JOIN orders o ON r.order_id = o.order_id
    INNER JOIN products p ON o.product_id = p.product_id
    WHERE r.return_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
    GROUP BY p.category
)

SELECT 
    om.category,
    om.total_orders,
    COALESCE(rm.total_returns, 0) AS total_returns,
    ROUND((COALESCE(rm.total_returns, 0) * 100.0 / NULLIF(om.total_orders, 0)), 2) AS return_rate_pct,
    om.total_revenue,
    COALESCE(rm.total_refunds, 0) AS total_refunds,
    COALESCE(rm.total_credits, 0) AS total_credits,
    (COALESCE(rm.total_refunds, 0) + COALESCE(rm.total_credits, 0)) AS total_concession_cost,
    ROUND(((COALESCE(rm.total_refunds, 0) + COALESCE(rm.total_credits, 0)) * 100.0 / NULLIF(om.total_revenue, 0)), 2) AS concession_impact_pct,
    CASE 
        WHEN (COALESCE(rm.total_returns, 0) * 100.0 / NULLIF(om.total_orders, 0)) > 20 THEN 'High Risk'
        WHEN (COALESCE(rm.total_returns, 0) * 100.0 / NULLIF(om.total_orders, 0)) > 10 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_category
FROM CategoryOrderMetrics om
LEFT JOIN CategoryReturnMetrics rm ON om.category = rm.category
ORDER BY total_concession_cost DESC;
