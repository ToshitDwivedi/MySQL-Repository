/*
BUSINESS PROBLEM: Identify vendors who consistently over-invoice Amazon 
compared to the Purchase Order (PO) price, indicating potential billing fraud 
or contract violations.

LOGIC:
1. Join Purchase Orders with Invoice records by vendor and item.
2. Calculate the variance between invoiced amount and PO amount.
3. Filter for vendors with consistent over-invoicing (>5% variance).
4. Aggregate by vendor to show total discrepancy and occurrence count.

BUSINESS IMPACT: Prevents overpayment, identifies vendor compliance issues, 
and supports contract renegotiations.
*/

WITH POInvoiceComparison AS (
    SELECT 
        po.vendor_id,
        v.vendor_name,
        po.po_id,
        po.item_id,
        po.po_amount,
        inv.invoice_id,
        inv.invoice_amount,
        inv.invoice_date,
        (inv.invoice_amount - po.po_amount) AS variance_amount,
        ROUND(((inv.invoice_amount - po.po_amount) / po.po_amount) * 100, 2) AS variance_pct
    FROM purchase_orders po
    INNER JOIN invoices inv 
        ON po.vendor_id = inv.vendor_id 
        AND po.item_id = inv.item_id
        AND po.po_id = inv.po_reference_id
    INNER JOIN vendors v 
        ON po.vendor_id = v.vendor_id
    WHERE inv.invoice_amount > po.po_amount
)

SELECT 
    vendor_id,
    vendor_name,
    COUNT(DISTINCT po_id) AS discrepancy_count,
    SUM(variance_amount) AS total_overcharged,
    ROUND(AVG(variance_pct), 2) AS avg_variance_pct,
    MIN(invoice_date) AS first_occurrence,
    MAX(invoice_date) AS last_occurrence
FROM POInvoiceComparison
WHERE variance_pct > 5.0  -- Flag vendors with >5% consistent overcharging
GROUP BY vendor_id, vendor_name
HAVING COUNT(DISTINCT po_id) >= 3  -- Show only vendors with 3+ incidents
ORDER BY total_overcharged DESC;
