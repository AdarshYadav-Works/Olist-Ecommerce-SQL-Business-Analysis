# Olist E-Commerce Sales & Customer Behavior Analysis

**SQL for Data Analysis | Business Analyst Portfolio Project**

![SQL Server](https://img.shields.io/badge/Database-SQL%20Server-CC2927)
![T--SQL](https://img.shields.io/badge/Language-T--SQL-2563EB)
![SSMS](https://img.shields.io/badge/Tool-SSMS%2022-475569)
![Analysis](https://img.shields.io/badge/Analysis-19%20Business%20Questions-0F766E)

## Project overview

This end-to-end SQL project analyzes historical transactions from the Brazilian Olist e-commerce marketplace to identify sales trends, customer retention opportunities, seller concentration, delivery performance and payment discrepancies. It combines relational database preparation, data quality assessment, business analysis, reusable reporting logic and a measured query optimization experiment.

The project uses **1,550,922 records across nine source tables**, with 33 organized SQL scripts, six verified foreign key relationships, a cleaned geolocation lookup and an order-level analytical view. The historical dataset covers order purchases from September 2016 to October 2018.

### Project highlights

| Business performance | Technical achievement |
| --- | --- |
| R$13.22M delivered merchandise GMV | 1.55M source-table records analyzed |
| 96,478 delivered orders | 33 SQL scripts organized |
| 93,358 distinct customers with delivered orders | 19 business questions addressed |
| 3.00% repeat purchase rate | 6 active, trusted foreign keys |
| 93.23% on-time delivery rate | 99,441 unique orders in reusable SQL view |
| 99.69% payment reconciliation match rate | **97.67% fewer logical reads** for the tested query |

## Business problem and objectives

Marketplace management needs a consistent understanding of where sales originate, which customers return, how sellers contribute to performance and where operational or financial exceptions occur. The analysis addresses five decision areas:

- **Commercial performance:** track GMV, order volumes, monthly trends and category contribution.
- **Customer strategy:** identify repeat customers, RFM segments and monthly cohort retention.
- **Marketplace management:** measure seller activity, product performance and sales concentration.
- **Operations and finance:** evaluate delivery reliability, customer reviews, payment preferences and reconciliation exceptions.
- **Reporting efficiency:** build reusable SQL reporting logic and evaluate indexing using actual SQL Server performance statistics.

## Tools and SQL skills

| Tool / technique | Application |
| --- | --- |
| Microsoft SQL Server Express | Relational database storage and query execution |
| SQL Server Management Studio 22 | CSV import, T-SQL development, validation and execution plans |
| SELECT, WHERE, GROUP BY, HAVING, ORDER BY | Filtering, aggregation and business summaries |
| INNER JOIN, LEFT JOIN, RIGHT JOIN | Combining related entities and retaining unmatched records where required |
| Subqueries, CTEs, temporary tables | Modular analysis and intermediate calculations |
| SUM, AVG, COUNT, COUNT(DISTINCT) | Financial and operational KPIs |
| CASE, COALESCE, NULLIF | Classification, missing-value handling and safe division |
| Window functions, date functions | Ranking, monthly growth, cumulative contribution and cohort analysis |
| Primary keys, foreign keys, SQL views | Data integrity and reusable reporting structures |
| Non-clustered indexing, STATISTICS IO/TIME | Workload-specific performance optimization |

## Dataset and database

**Source:** [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Database:** `Olist_Ecommerce`  
**Currency:** Brazilian real (BRL / R$)

| SQL table | Records | Description |
| --- | ---: | --- |
| `customers` | 99,441 | Order-associated customer identifiers and locations |
| `orders` | 99,441 | Order status and purchase/delivery timestamps |
| `order_items` | 112,650 | Products, sellers, item prices and freight |
| `products` | 32,951 | Product attributes and categories |
| `payments` | 103,886 | Payment methods, installments and values |
| `sellers` | 3,095 | Seller identifiers and locations |
| `reviews` | 99,224 | Customer review records and scores |
| `category_translation` | 71 | Portuguese-to-English category mappings (header excluded) |
| `geolocation` | 1,000,163 | Raw ZIP-prefix and coordinate observations |
| **Total** | **1,550,922** | Source-table records, not unique transactions |

A separate `geolocation_clean` table contains 19,011 unique ZIP prefixes; it is excluded from the source record total to avoid counting derived data twice.

### Relational database design

The six enforced foreign keys connect customers to orders, orders to order items/payments/reviews, and products and sellers to order items. Category translations and geolocation are supporting lookup data, not additional enforced foreign key relationships.

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : customer_id
    ORDERS ||--o{ ORDER_ITEMS : order_id
    PRODUCTS ||--o{ ORDER_ITEMS : product_id
    SELLERS ||--o{ ORDER_ITEMS : seller_id
    ORDERS ||--o{ PAYMENTS : order_id
    ORDERS ||--o{ REVIEWS : order_id
```

All six foreign key constraints were verified as active and trusted. Referential checks reported zero orphan records for those relationships.

[Database structure](Screenshots/01_database_tables.webp) · [Record counts](Screenshots/02_database_record_counts.webp) · [Foreign key verification](Screenshots/03_foreign_key_relationships.webp)

## Methodology

1. **Database preparation:** create the database, import nine CSV files, assign appropriate SQL data types and keys, and standardize table names.
2. **Validation:** verify row counts, distinct IDs, duplicate keys, missing values and relationship integrity. Preserve leading zeros in ZIP prefixes and legitimate missing timestamps.
3. **Data cleaning:** remove the imported translation header, standardize reporting categories with an `Unknown` fallback, screen geolocation anomalies and create a unique ZIP-prefix lookup without deleting raw observations.
4. **Business analysis:** define order-level financial measures and analyze sales, customers, payments, sellers, logistics and regional performance.
5. **Advanced analysis:** apply RFM segmentation, Pareto concentration, monthly cohorts, reconciliation and above-average product/seller activity queries.
6. **Reporting and optimization:** create `dbo.vw_Order_Summary`, validate its granularity, create a composite non-clustered index and compare actual execution plans and logical reads.

### Data quality findings

| Quality check | Observed result |
| --- | ---: |
| Negative product prices / freight / payments | 0 each |
| Invalid review scores / delivery before purchase | 0 each |
| Zero-value payment records | 9 |
| Delivered orders without delivery date | 8 |
| Orders without payment records | 1 |
| Orders without order items | 775 |
| Coordinates outside selected screening bounds | 31 |
| Unique cleaned ZIP prefixes | 19,011 |
| Duplicate ZIP prefixes in cleaned lookup | 0 |

Exceptions are documented rather than automatically treated as errors or deleted. For example, cancelled or unavailable orders may legitimately lack items or delivery dates. The geographical bounding box is an approximate screening rule, not an exact national boundary test.

[Geolocation cleaning](Screenshots/04_geolocation_cleaning.webp) · [Final quality assessment](Screenshots/05_data_quality_assessment.webp)

## Executive business KPIs

| KPI | Result |
| --- | ---: |
| Total orders (all statuses) | 99,441 |
| Delivered orders | 96,478 |
| Cancelled orders | 625 |
| Delivery success rate | 97.02% |
| Cancellation rate | 0.63% |
| Gross merchandise value (GMV) | R$13,221,498.11 |
| Recorded freight value | R$2,198,275.64 |
| Recorded payment value | R$15,422,461.77 |
| Average order merchandise value | R$137.04 |
| Distinct customers with delivered orders | 93,358 |
| Historical merchandise value per customer | R$141.62 |

**Metric definitions:** GMV is the sum of item prices, excluding freight, for delivered orders. GMV is not marketplace commission revenue, profit or net income. Payment value is separately aggregated from payment records; freight is the recorded charge, not necessarily actual logistics cost. AOV uses orders with sales records. Customer metrics use `customer_unique_id`, not the order-associated `customer_id`. Delivery success uses all orders, while on-time delivery uses valid delivered records with the necessary dates.

<details open>
<summary>SQL evidence — executive KPI results</summary>

![Executive business KPI query output](Screenshots/07_executive_kpis.webp)

</details>

## Key business findings

### 1. Sales and product performance

- November 2017 was the highest-GMV month in the reported monthly sales output, at **R$987,765.37**.
- Health & Beauty was the leading reporting category, with R$1,233,131.72 in GMV (9.33% of total).
- The five highest-GMV categories contributed approximately 39.83% of GMV.
- The highest-performing product generated R$63,560 in GMV versus an average of R$410.40 across products with delivered sales.

| Top category | GMV | GMV share |
| --- | ---: | ---: |
| Health & Beauty | R$1,233,131.72 | 9.33% |
| Watches & Gifts | R$1,166,176.98 | 8.82% |
| Bed, Bath & Table | R$1,023,434.76 | 7.74% |
| Sports & Leisure | R$954,852.55 | 7.22% |
| Computers & Accessories | R$888,724.61 | 6.72% |

[Monthly trends](Screenshots/08_monthly_sales_trends.webp) · [Product category performance](Screenshots/09_product_category_performance.webp)

### 2. Customer behavior, RFM and retention

| Customer segment | Customers | Share | Historical GMV per customer |
| --- | ---: | ---: | ---: |
| One-time | 90,557 | 97.00% | R$137.96 |
| Repeat | 2,801 | 3.00% | R$260.05 |

Repeat customers generated approximately 88.50% more historical GMV per customer than one-time customers. This is a descriptive comparison, not a prediction of future customer lifetime value.

RFM (recency, frequency and monetary value) segmentation identified six groups:

| Segment | Customers |
| --- | ---: |
| Inactive One-Time Customers | 53,810 |
| Other One-Time Customers | 18,968 |
| Recent One-Time Customers | 17,779 |
| At-Risk Repeat Customers | 1,571 |
| Other Repeat Customers | 1,012 |
| Champions | 218 |

The 19 reported monthly cohorts span January 2017 to July 2018. Observable Month 1 retention ranged from 0.18% to 0.72%, reinforcing the need to investigate second-purchase opportunities. Unobserved months remain NULL rather than being treated as zero retention.

<details>
<summary>SQL evidence — customer behavior and cohort analysis</summary>

![Customer purchasing behavior](Screenshots/10_customer_behavior.webp)

![Customer cohort retention](Screenshots/16_cohort_retention.webp)

</details>

[RFM segmentation](Screenshots/14_rfm_segmentation.webp)

### 3. Seller and product concentration

Of 3,095 registered sellers, 2,970 had delivered sales during the observed period, and 125 had no delivered sales. The top 10 sellers contributed 13.27% of GMV.

| Entity | Top 20% GMV share | Share of entities required to reach 80% GMV |
| --- | ---: | ---: |
| Customers | 56.62% | 45.00% |
| Products | 74.82% | 25.93% |
| Sellers | 82.29% | 17.95% |

Seller concentration presents an opportunity for strategic partner support as well as a dependency risk. The Pareto principle is evaluated empirically rather than assumed to hold for every entity.

[Seller performance](Screenshots/12_seller_performance.webp) · [Pareto analysis](Screenshots/15_pareto_analysis.webp)

### 4. Delivery and customer satisfaction

Among 96,470 delivered orders with valid dates, 89,936 were on time and 6,534 were late. Average delivery duration was 12.50 calendar-day boundaries.

| Measure | On-time delivery | Late delivery |
| --- | ---: | ---: |
| Delivery share | 93.23% | 6.77% |
| Average review score (out of 5) | 4.29 | 2.27 |
| Negative rating share among reviewed orders | 9.23% | 62.36% |

Late deliveries were associated with lower ratings. This relationship does not, by itself, establish causality.

![Delivery performance and customer satisfaction](Screenshots/13_delivery_customer_satisfaction.webp)

### 5. Regional sales and logistics

São Paulo contributed 38.33% of delivered GMV, followed by Rio de Janeiro (13.31%) and Minas Gerais (11.74%). The three states together accounted for approximately 63.38% of GMV. Alagoas showed a 21.41% late delivery rate (85 of 397 valid deliveries), compared with 6.77% overall.

[Regional sales and delivery performance](Screenshots/17_regional_performance.webp)

### 6. Payment behavior and reconciliation

Credit cards contributed 78.46% of recorded payment value for delivered orders, with an average of 3.50 installments per credit card payment transaction. Boleto contributed 17.96%.

The reconciliation compares aggregated recorded payments against merchandise GMV plus freight at the order level, using a one-cent matching tolerance.

| Reconciliation status | Orders |
| --- | ---: |
| Matched | 96,178 |
| Above expected | 260 |
| Below expected | 39 |
| Missing payment | 1 |
| **Total** | **96,478** |

| Financial measure | Result |
| --- | ---: |
| Expected payments | R$15,419,773.75 |
| Recorded payments | R$15,422,461.77 |
| Net difference | R$2,688.02 |
| Absolute difference (orders with comparable amounts) | R$3,233.00 |
| Expected amount on missing-payment order | R$143.46 |

The net calculation treats the missing recorded payment as zero, while the absolute difference excludes the missing-payment order. Differences require investigation; they are not evidence of fraud or confirmed financial loss.

[Payment methods](Screenshots/11_payment_analysis.webp) · [Installments](Screenshots/11_payment_analysis_part2.webp) · [Financial reconciliation](Screenshots/18_financial_reconciliation.webp)

## Reusable SQL analytical view

`dbo.vw_Order_Summary` provides one row per order with customer details, order status, merchandise GMV, freight, payments and delivery measures. Order items and payments are aggregated separately by `order_id` before joining, preventing many-to-many multiplication of financial values. Missing payments remain NULL.

Validation returned **99,441 records, 99,441 unique order IDs and zero duplicate orders**. Delivered-order financial totals matched the executive KPIs.

Example reporting query:

```sql
SELECT customer_state,
       COUNT(*) AS Delivered_Orders,
       CAST(SUM(Order_GMV) AS DECIMAL(18,2)) AS Total_GMV
FROM dbo.vw_Order_Summary
WHERE order_status = 'delivered'
GROUP BY customer_state
ORDER BY Total_GMV DESC;
```

[View validation evidence](Screenshots/19_order_summary_view.png)

## SQL performance optimization

A controlled before-and-after comparison was performed on a monthly delivered-order count. The same filter and business result were retained after creating a composite non-clustered index.

```sql
-- Index used in the experiment (create only once)
CREATE NONCLUSTERED INDEX IX_Orders_Status_PurchaseDate
ON dbo.orders (order_status, order_purchase_timestamp);
```

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT COUNT(*) AS Delivered_Orders
FROM dbo.orders
WHERE order_status = 'delivered'
  AND order_purchase_timestamp >= '2018-05-01'
  AND order_purchase_timestamp < '2018-06-01';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
```

| Measure | Before | After |
| --- | ---: | ---: |
| Logical page reads | 2,362 | 55 |
| Physical reads | 0 | 0 |
| Reported CPU time | 15 ms | 0 ms |
| Observed elapsed time | 202 ms | 2 ms |
| Delivered orders | 6,749 | 6,749 |
| Access method | Clustered Index Scan | Non-Clustered Index Seek |

**Result: 97.67% fewer logical reads and 99.01% lower elapsed time in the recorded comparison.** The index supports the equality predicate followed by the date-range predicate. A reported CPU time of 0 ms reflects timing resolution, not an absence of CPU work. Timing is environment-dependent; logical reads provide stronger evidence for this specific workload. The improvement is not a claim about all database queries.

<details open>
<summary>Before and after actual execution plans</summary>

**Before — Clustered Index Scan**

![Baseline execution plan](Screenshots/21_before_execution_plan.png)

**After — Non-Clustered Index Seek**

![Optimized execution plan](Screenshots/23_after_execution_plan.png)

</details>

[Index verification](Screenshots/20_index_optimization.png) · [Original baseline statistics](Screenshots/22_before_statistics.txt) · [Original optimized statistics](Screenshots/24_after_statistics.txt)

## Strategic recommendations

| Priority | Evidence | Recommended action | KPI to monitor |
| --- | --- | --- | --- |
| Customer retention | 3.00% repeat purchase rate | Test post-purchase engagement and second-order incentives | 30/60/90-day repeat rate |
| Delivery reliability | 62.36% negative rating share for late reviewed orders | Pilot delay alerts and investigate carrier performance | Late delivery rate; review score |
| Seller resilience | Top 20% of sellers account for 82.29% of GMV | Support strategic sellers and diversify seller participation | Seller concentration; active seller rate |
| Product availability | Top five categories account for about 39.83% of GMV | Prioritize availability monitoring for key categories | Stockout rate (additional data needed) |
| Regional operations | Alagoas late delivery rate is 21.41% | Investigate regional shipping routes and carrier service levels | State-level on-time rate |
| Financial controls | 300 reconciliation exceptions | Introduce automated reconciliation checks and exception review | Match rate; unresolved exceptions |
| Reporting efficiency | 97.67% fewer logical reads for tested query | Retain and periodically assess workload-specific indexes | Logical reads; index maintenance cost |

These are proposed actions for testing, not implemented interventions or measured business improvements.

## Repository structure

```text
Olist-Ecommerce-SQL-Business-Analysis/
├── README.md
├── SQL/
│   ├── 01_database_creation.sql
│   ├── 02_customers_validation.sql
│   ├── 03_orders_validation.sql
│   ├── ...
│   ├── 30_financial_payment_reconciliation.sql
│   ├── 31_advanced_subqueries_and_joins.sql
│   ├── 32_order_summary_view.sql
│   └── 33_index_and_query_optimization.sql
├── Screenshots/
│   ├── 07_executive_kpis.webp
│   ├── 21_before_execution_plan.png
│   ├── 22_before_statistics.txt
│   ├── 23_after_execution_plan.png
│   └── 24_after_statistics.txt
└── Documentation/
    ├── Business_Analysis_Report.docx
    ├── Interview_Preparation_Guide.docx
    └── SQL_Learning_Guide.docx
```

The nine source CSV files can be downloaded separately from Kaggle. Raw data does not need to be committed to the repository. Review the dataset's usage terms before redistribution.

### SQL script roadmap

| Scripts | Purpose |
| --- | --- |
| 01–05 | Database creation, initial validation, table naming and record counts |
| 06–12 | Source table validation |
| 13–14 | Relationship validation and foreign key constraints |
| 15–17 | Geolocation cleaning, category standardization and quality checks |
| 18–25 | Order status, executive KPIs, sales trends, category/customer/payment/seller analysis and delivery satisfaction |
| 26–31 | RFM, Pareto, cohort, regional, payment reconciliation and advanced joins/subqueries |
| 32 | Reusable analytical view and validation |
| 33 | Index creation, performance measurement and results |

## Project documentation

- [Business Analysis Report](Documentation/Business_Analysis_Report.docx) — project findings and business recommendations.
- [SQL Learning Guide](Documentation/SQL_Learning_Guide.docx) — methodology, SQL concepts and examples.
- [Interview Preparation Guide](Documentation/Interview_Preparation_Guide.docx) — project-specific questions and answers.

## How to reproduce the analysis

1. Install SQL Server and SSMS, connect to an available SQL Server instance, and download/extract the nine Olist CSV files from the linked dataset.
2. Run the database creation script once. Select the `Olist_Ecommerce` database in each query tab.
3. Import the CSV files using SSMS and configure the table names and appropriate column types. Use `varchar`/`nvarchar` for identifiers and ZIP prefixes, date/time types for timestamps, and decimal types for money. Retain legitimate NULLs. Use the table names listed above; the rename script documents the orders-table naming step. Inspect imported translation headers and use the existing standardization steps as applicable.
4. Run validation, relationship checks and cleaning scripts in dependency order. Add the six foreign keys only after the related tables exist and integrity checks pass.
5. Execute the business-analysis scripts (18–31), then the analytical view script (32).
6. For a fresh performance experiment, capture the baseline before creating the new index, then create and verify the index and rerun the same query. Enable the actual execution plan in SSMS (`Ctrl+M`) and use the recorded IO/time statistics.

**Rerun caution:** This project uses manual CSV import and some one-time DDL operations. Do not blindly execute every script against an already-prepared database. Review creation, renaming, constraint and index statements first. The original baseline statistics are preserved in the evidence folder and do not require removing an existing index.

## Limitations and future scope

- Historical marketplace data is not representative of current performance without updated records.
- The dataset does not establish marketplace profitability, acquisition cost, inventory availability or true customer lifetime value.
- Delivered-order filters exclude other statuses from merchandise performance measures. Delivery and review results use their own eligible populations.
- Cohort results depend on the observation window; recent cohorts have incomplete follow-up. Early monthly growth rates can be inflated by very small starting values, and missing calendar months complicate month-over-month comparison.
- RFM thresholds, approximate geographic screening and reconciliation tolerance are analytical choices. Payment discrepancies and missing records require further investigation.
- Some evidence screenshots show representative ranked rows or partial result grids; complete results can be regenerated with the SQL scripts.
- The index benchmark is a single workload comparison, not a comprehensive performance or production-readiness test.

Future extensions include a Power BI executive dashboard, deeper customer retention experiments, carrier-level delivery analysis where data is available, and repeated index benchmarking across reporting workloads.

## Conclusion

This project demonstrates the ability to translate business questions into structured SQL analysis, validate relational data, communicate findings, and improve reporting efficiency using measured technical evidence. The strongest opportunities identified are customer retention, delivery reliability, seller concentration management and financial exception monitoring.

*Portfolio analysis using the public Olist dataset; not an official Olist business report.*
