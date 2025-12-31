/*
BUSINESS PROBLEM: Analyze if shipping containers are being under-utilized, 
which increases "Cost per Unit" for Amazon Logistics.

LOGIC: Calculate volume utilization percentage per shipment and flag 
shipments below 75% capacity threshold.

BUSINESS IMPACT: Optimizes logistics costs by identifying inefficient 
shipments, enabling route consolidation and reducing cost per unit shipped.
*/

SELECT 
    shipment_id,
    origin_fc, -- Fulfillment Center
    destination_region,
    container_type,
    actual_volume_cuft,
    max_capacity_cuft,
    ROUND((actual_volume_cuft / max_capacity_cuft) * 100, 2) AS utilization_pct
FROM shipments
WHERE ship_date >= DATE_SUB(CURRENT_DATE, INTERVAL 30 DAY)
  AND (actual_volume_cuft / max_capacity_cuft) < 0.75 -- Flagging under 75% use
ORDER BY utilization_pct ASC;
