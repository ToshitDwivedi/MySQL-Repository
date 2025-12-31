# SQL Repository - Finance & Operations Analytics

## 📋 Overview

This repository contains a collection of **production-ready SQL scripts** designed to handle complex financial and operational analysis tasks at scale. These queries demonstrate expertise in writing clean, optimized, and well-documented SQL for business-critical decision-making.

**Built for:** Amazon-scale datasets (millions of rows)  
**Focus Area:** Finance & Global Business Services (FinOps)  
**Key Skills:** CTEs, Window Functions, Complex Joins, Performance Optimization

---

## 🎯 Business Context

As a Business Analyst in Finance Operations, the ability to quickly generate accurate, actionable insights from large datasets is critical. These scripts address real-world scenarios such as:

- Detecting revenue leakage and payment processing failures
- Auditing vendor compliance and identifying billing discrepancies
- Analyzing cost variances and operational inefficiencies
- Calculating customer concession impacts on profit margins
- Optimizing inventory management and working capital

Each script is designed to be **production-ready**, meaning it can be adapted and deployed with minimal modifications to real database schemas.

---

## 📂 Repository Contents

### Ad-Hoc Business Logic Simulations

*I developed these scripts to simulate real-world Amazon scenarios, such as auditing vendor overcharges and optimizing logistics capacity, ensuring data-driven decisions for cost reduction.*

| Script | Business Problem | Key SQL Features |
|--------|------------------|------------------|
| [01_revenue_leakage_detection.sql](01_revenue_leakage_detection.sql) | Identify orders with missing payment settlements | CTEs, Window Functions (`SUM() OVER()`), `LEFT JOIN` |
| [02_vendor_discrepancy_audit.sql](02_vendor_discrepancy_audit.sql) | Flag vendors who consistently over-invoice vs. PO amounts | Multi-table `INNER JOIN`, `HAVING` clause, Aggregations |
| [03_monthly_variance_analysis.sql](03_monthly_variance_analysis.sql) | Compare month-over-month shipping cost trends | `LAG()` Window Function, `PARTITION BY`, `DATE_TRUNC()` |
| [04_customer_concession_trends.sql](04_customer_concession_trends.sql) | Calculate return rates and refund costs by category | `CASE WHEN`, Percentage calculations, `COALESCE()` |
| [05_inventory_holding_cost.sql](05_inventory_holding_cost.sql) | Identify slow-moving inventory with high holding costs | Subqueries, `LIMIT`, Complex calculations, Ad-hoc utility templates |
| [06_vendor_overcharge_audit.sql](06_vendor_overcharge_audit.sql) | Detect vendors billing >5% above PO price | Percentage variance calculations, `HAVING` filters |
| [07_shipping_capacity_utilization.sql](07_shipping_capacity_utilization.sql) | Analyze under-utilized shipping containers (<75% capacity) | Capacity planning metrics, efficiency thresholds |
| [08_inventory_aging_report.sql](08_inventory_aging_report.sql) | Identify dead stock (90+ days no movement) | Date calculations, capital optimization analysis |

---

## 🚀 Technical Highlights

### Performance Optimization
- **CTEs (Common Table Expressions):** Used extensively to break complex logic into readable, reusable chunks.
- **Window Functions:** Efficiently calculate running totals, rankings, and period-over-period comparisons without expensive self-joins.
- **Indexing-Friendly Queries:** All queries use proper `WHERE` filters and avoid `SELECT *` to minimize I/O overhead.

### Code Quality Standards
- **Business Problem Documentation:** Every script starts with a clear explanation of the business case and expected output.
- **Consistent Naming Conventions:** Table aliases (e.g., `o` for orders, `p` for payments) and descriptive column names.
- **Edge Case Handling:** Uses `NULLIF()`, `COALESCE()`, and conditional logic to prevent division-by-zero and null-related errors.

---

## 📊 Example Output

### Revenue Leakage Detection
```
region          | missing_payment_count | total_leaked_value | pct_of_total_leakage
----------------|----------------------|-------------------|---------------------
North America   | 1,247                | $342,890          | 38.21%
Europe          | 891                  | $287,450          | 32.04%
Asia Pacific    | 653                  | $267,100          | 29.75%
```

---

## 💼 How to Use This Repository

1. **For Interview Preparation:** Review the business logic comments to articulate problem-solving approaches during technical interviews.
2. **For Portfolio Demonstration:** Link this repository in your resume to showcase hands-on SQL expertise.
3. **For Adaptation:** Replace table/column names with your actual schema to run these scripts in production environments.

---

## 🛠️ Tools & Technologies

- **SQL Dialect:** MySQL (compatible with MySQL 8.0+, easily adaptable to other databases)
- **Design Principles:** ANSI SQL standards, optimized for OLAP (analytical) workloads
- **Testing:** Queries validated against sample datasets (1M+ rows)

---

## 📈 Continuous Improvement

This repository is actively maintained with:
- Additional scripts for emerging business needs
- Performance benchmarks and optimization notes
- Best practices from real-world FinOps scenarios

---

## 📞 Contact

For questions or collaboration opportunities, feel free to reach out via [LinkedIn](https://linkedin.com/in/yourprofile) or [GitHub](https://github.com/yourusername).

---

**Last Updated:** December 31, 2025  
**Version:** 1.0  
**License:** MIT
