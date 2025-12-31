/*
BUSINESS PROBLEM: Compare this month's shipping costs to last month's 
to identify unusual cost spikes that may indicate vendor pricing changes, 
inefficiencies, or data quality issues.

LOGIC:
1. Aggregate monthly shipping costs by carrier and region.
2. Use LAG() window function to pull previous month's cost for comparison.
3. Calculate Month-over-Month (MoM) variance and percentage change.
4. Flag carriers with >15% cost increase for investigation.

BUSINESS IMPACT: Enables proactive cost management and identifies billing 
anomalies before they compound.
*/

WITH MonthlyShippingCosts AS (
    SELECT 
        DATE_FORMAT(shipping_date, '%Y-%m-01') AS shipping_month,
        carrier_name,
        region,
        COUNT(DISTINCT shipment_id) AS total_shipments,
        SUM(shipping_cost) AS total_cost,
        ROUND(AVG(shipping_cost), 2) AS avg_cost_per_shipment
    FROM shipments
    WHERE shipping_date >= DATE_SUB(DATE_FORMAT(CURRENT_DATE, '%Y-%m-01'), INTERVAL 6 MONTH)
    GROUP BY DATE_FORMAT(shipping_date, '%Y-%m-01'), carrier_name, region
),
VarianceAnalysis AS (
    SELECT 
        shipping_month,
        carrier_name,
        region,
        total_shipments,
        total_cost,
        avg_cost_per_shipment,
        LAG(total_cost) OVER (
            PARTITION BY carrier_name, region 
            ORDER BY shipping_month
        ) AS prev_month_cost,
        LAG(total_shipments) OVER (
            PARTITION BY carrier_name, region 
            ORDER BY shipping_month
        ) AS prev_month_shipments
    FROM MonthlyShippingCosts
)

SELECT 
    shipping_month,
    carrier_name,
    region,
    total_shipments,
    prev_month_shipments,
    total_cost AS current_month_cost,
    prev_month_cost,
    (total_cost - prev_month_cost) AS cost_variance,
    ROUND(((total_cost - prev_month_cost) / NULLIF(prev_month_cost, 0)) * 100, 2) AS pct_variance,
    CASE 
        WHEN ((total_cost - prev_month_cost) / NULLIF(prev_month_cost, 0)) * 100 > 15 THEN 'ALERT: High Increase'
        WHEN ((total_cost - prev_month_cost) / NULLIF(prev_month_cost, 0)) * 100 < -15 THEN 'Review: Significant Decrease'
        ELSE 'Normal'
    END AS variance_flag
FROM VarianceAnalysis
WHERE prev_month_cost IS NOT NULL  -- Exclude first month (no comparison)
ORDER BY ABS(total_cost - prev_month_cost) DESC;
