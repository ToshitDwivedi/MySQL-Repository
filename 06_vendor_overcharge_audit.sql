/*
BUSINESS PROBLEM: Identify vendors whose invoice prices are >5% higher 
than the Purchase Order (PO) price, leading to overpayment.

LOGIC: 
1. Join PO details with Invoice details.
2. Calculate the percentage difference.
3. Filter for differences exceeding the 5% threshold.

BUSINESS IMPACT: Prevents overpayment to vendors, supports contract compliance 
audits, and identifies potential billing errors or fraud.
*/

SELECT 
    v.vendor_name,
    v.vendor_id,
    COUNT(i.invoice_id) AS discrepancy_count,
    ROUND(AVG((i.unit_price - po.unit_price) / po.unit_price * 100), 2) AS avg_pct_overcharge,
    SUM(i.line_total - (po.unit_price * i.quantity)) AS total_potential_loss
FROM vendors v
JOIN purchase_orders po ON v.vendor_id = po.vendor_id
JOIN invoices i ON po.po_id = i.po_id
WHERE i.unit_price > (po.unit_price * 1.05)
GROUP BY 1, 2
HAVING total_potential_loss > 1000
ORDER BY total_potential_loss DESC;
