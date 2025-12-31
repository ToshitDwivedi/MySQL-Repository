/*
BUSINESS PROBLEM: Calculate inventory holding costs to identify slow-moving 
products that are tying up warehouse space and capital. This utility script 
also serves as a template for ad-hoc "Top N" analysis requests.

LOGIC:
1. Calculate days in inventory for each product.
2. Compute holding cost based on warehouse storage fees and capital cost.
3. Use subqueries to rank products by total holding cost.
4. Identify Top 10 highest-cost items for clearance/discount prioritization.

BUSINESS IMPACT: Reduces working capital requirements and optimizes 
warehouse space utilization.
*/

WITH InventoryAging AS (
    SELECT 
        i.product_id,
        p.product_name,
        p.category,
        i.warehouse_id,
        w.warehouse_location,
        i.quantity_on_hand,
        i.unit_cost,
        (i.quantity_on_hand * i.unit_cost) AS inventory_value,
        i.last_sold_date,
        DATEDIFF(CURRENT_DATE, i.last_sold_date) AS days_in_inventory,
        -- Holding cost calculation: Storage fee ($0.50/day/unit) + Capital cost (15% annual rate)
        (i.quantity_on_hand * 0.50 * DATEDIFF(CURRENT_DATE, i.last_sold_date)) AS storage_cost,
        (i.quantity_on_hand * i.unit_cost * 0.15 * DATEDIFF(CURRENT_DATE, i.last_sold_date) / 365.0) AS capital_cost
    FROM inventory i
    INNER JOIN products p ON i.product_id = p.product_id
    INNER JOIN warehouses w ON i.warehouse_id = w.warehouse_id
    WHERE i.quantity_on_hand > 0
),
TotalHoldingCost AS (
    SELECT 
        product_id,
        product_name,
        category,
        warehouse_location,
        quantity_on_hand,
        inventory_value,
        days_in_inventory,
        storage_cost,
        capital_cost,
        (storage_cost + capital_cost) AS total_holding_cost
    FROM InventoryAging
)

-- Top 10 Products with Highest Holding Costs
SELECT 
    product_id,
    product_name,
    category,
    warehouse_location,
    quantity_on_hand,
    ROUND(inventory_value, 2) AS inventory_value,
    days_in_inventory,
    ROUND(total_holding_cost, 2) AS total_holding_cost,
    ROUND((total_holding_cost / NULLIF(inventory_value, 0)) * 100, 2) AS holding_cost_pct_of_value
FROM TotalHoldingCost
WHERE days_in_inventory > 90  -- Focus on items older than 90 days
ORDER BY total_holding_cost DESC
LIMIT 10;

/*
ALTERNATIVE USE CASES (modify the final SELECT as needed):

-- Top 10 Customers by Spend (Last 12 Months):
SELECT customer_id, SUM(order_value) AS total_spend
FROM orders
WHERE order_date >= DATE_SUB(CURRENT_DATE, INTERVAL 12 MONTH)
GROUP BY customer_id
ORDER BY total_spend DESC
LIMIT 10;

-- Top 10 Failed Transactions by Error Type:
SELECT error_code, COUNT(*) AS failure_count, SUM(transaction_amount) AS lost_revenue
FROM transactions
WHERE status = 'Failed'
GROUP BY error_code
ORDER BY failure_count DESC
LIMIT 10;
*/
