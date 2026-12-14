# Olist-E-Commerce

# 🛒 Olist E-Commerce — Data Cleaning & Exploratory Data Analysis

An end-to-end EDA project on the **Olist Brazilian E-Commerce** dataset. I merged the 9 source CSV files into one analysis-ready table (keeping only the business-relevant columns), cleaned it, and explored delivery performance, shipping costs, product categories, payments and customer reviews to pull out business insights.

---
## 📌 Project Overview

| | |
|---|---|
| **Goal** | Understand what drives delivery time, shipping cost and customer satisfaction on a marketplace |
| **Data** | Olist Brazilian E-Commerce Public Dataset (9 CSV files) |
| **Final table** | 25,326 rows × 24 columns (26 after feature engineering), 0 duplicate rows |
| **Tools** | Python, Pandas, NumPy, Matplotlib, Seaborn, Jupyter / Google Colab, PostgreSQL (pgAdmin), Excel |

---

## 🗂️ Dataset

The 9 original CSVs (orders, order items, customers, sellers, products, payments, reviews, category translation, etc.) were merged into a single table, keeping only the columns needed for analysis:

- **Order info:** `order_id`, `order_item_id`, `customer_unique_id`, `order_status`
- **Timestamps:** `order_purchase_timestamp`, `order_approved_at`, `order_delivered_carrier_date`, `order_delivered_customer_date`, `order_estimated_delivery_date`
- **Money:** `price`, `freight_value`, `payment_types`, `payment_installments_max`
- **Product:** `product_category_name_english`, `product_weight_g`, `product_length_cm`, `product_height_cm`, `product_width_cm`, `product_photos_qty`
- **Reviews:** `review_score_mean`, `review_count`
- **Geography:** `customer_state`, `seller_state`, `seller_id`

**Engineered features:** `delivery_days` (purchase → customer delivery, in days) and `delivery_status` (Earlier / Later vs. the estimated delivery date), plus `purchase_year` and `purchase_month` extracted from the purchase timestamp.

---

## 🧹 Data Cleaning

| Issue | Rows affected | Decision |
|---|---|---|
| Date columns stored as text | 5 columns | Converted to `datetime64` |
| Missing `order_approved_at` | 3 | Filled with `order_purchase_timestamp` |
| Missing `product_category_name_english` | 381 | Filled with `'Unknown'` |
| Missing `product_photos_qty`, `review_count` | 376 / 191 | Filled with `0` |
| Missing product weight & dimensions | 3 each | Filled with column **median** |
| Missing delivery dates (`shipped`, `canceled`, `invoiced`, `processing`…) | 583 / 301 | **Kept as null** — these orders were never delivered, so imputing would be wrong |
| Missing `review_score_mean` | 191 | **Kept as null** — keeps average ratings unbiased |
| Outliers (IQR method) in price, freight, delivery days, weight, installments | — | **Kept** — they reflect real expensive / heavy / long-distance orders; handled with median & percentile reporting instead of dropping |

---

## 🔍 EDA Workflow

1. **Load & understand** the dataset (shape, dtypes, columns)
2. **Data quality assessment** — nulls, duplicates, data types
3. **Univariate analysis** — order status, orders by state, delivery time, price & freight, payment types, installments, top categories, review ratings
4. **Bivariate analysis** — delivery time vs. reviews, early/on-time/late vs. reviews, state-wise delivery & freight, same-state vs. cross-state
5. **Multivariate analysis** — payment type × installments × price, seller state × customer state × freight, photos × price × review
6. **Outlier & missing value analysis**
7. **Feature relationships** — correlation heatmap, category economics, route patterns
8. **Business insights & conclusions**

---

## 📊 Key Findings

**Orders & delivery**
- **97.8%** of unique orders are `delivered`; shipped, canceled, invoiced and processing together make up the rest.
- Delivery time is right-skewed: **mean 12.5 days**, **median 10.2 days**, 90th percentile ~23 days, 99th percentile ~45 days (max 208).
- **São Paulo (SP)** leads by a wide margin in order volume (10,736 items), followed by RJ, MG, RS and PR.

**Delivery speed and reviews**
- Low ratings go with long deliveries: 1-star reviews average **19.6 days**, 5-star reviews average **10.7 days**.

**Same-state vs. cross-state shipping**

| | Items | Avg delivery | Avg freight | Late rate | Avg review |
|---|---|---|---|---|---|
| Same-state | 8,935 | 7.96 days | 13.26 | 6.31% | 4.20 |
| Cross-state | 15,633 | 15.04 days | 23.78 | 8.83% | 4.02 |

Cross-state orders take nearly **2× as long** and cost noticeably more to ship.

**Categories**
- Highest volume: `bed_bath_table`, `health_beauty`, `sports_leisure`, `furniture_decor`, `computers_accessories`.
- Highest average price (≥100 items): `small_appliances` (~291) and `musical_instruments` (~248).
- `office_furniture` has the highest freight (~41.6) and a lower average review (3.56).

**Payments**
- `credit_card` dominates (18,775 rows), with ~3.7 installments on average; `boleto` and `debit_card` are mostly single-payment.
- Number of product photos has almost no linear correlation with price (0.05) or review score (0.02).

---
## 💡 Business Recommendations

1. **Shorten and stabilise delivery times** — faster dispatch and more realistic delivery estimates should help ratings.
2. **Reduce cross-state friction** — place inventory and sellers closer to high-demand states (SP, RJ, MG, RS, PR).
3. **Rethink heavy / bulky categories** — better packaging, carrier selection and transparent freight pricing for furniture.
4. **Keep installment options** for high-value carts, since credit-card buyers spend more per item.

---
## 🗄️ SQL Analysis (PostgreSQL)

After the Python EDA, I loaded the cleaned table into **PostgreSQL** and answered 15 business questions with SQL, moving from basic aggregations to CTEs and subqueries.

**Table:** `olist` — one row per order item, composite primary key `(order_id, order_item_id)`. Prices use `NUMERIC`, dates use `TIMESTAMP`, and nulls are kept where an order never reached that stage (e.g. undelivered orders have no delivery date).

### Questions answered

| Level | # | Business question | SQL concepts |
|---|---|---|---|
| Basic | 1 | Total unique orders, customers, sellers and revenue | `COUNT(DISTINCT)`, `SUM` |
| Basic | 2 | Orders and share (%) by order status | `GROUP BY`, subquery |
| Basic | 3 | Top 10 customer states by orders and revenue | `GROUP BY`, `ORDER BY`, `LIMIT` |
| Basic | 4 | Top 10 product categories by revenue | `GROUP BY`, `ORDER BY`, `LIMIT` |
| Basic | 5 | Most used payment type and its average order value | `GROUP BY`, `ROUND` |
| Basic | 6 | Average (and median) delivery time of delivered orders | `AVG`, `PERCENTILE_CONT` |
| Intermediate | 7 | Month-wise orders and revenue trend, 2017 vs 2018 | multi-column `GROUP BY` |
| Intermediate | 8 | States with the highest late-delivery rate | `FILTER`, `HAVING` |
| Intermediate | 9 | Same-state vs. cross-state: delivery days, freight, late rate | `CASE WHEN` |
| Intermediate | 10 | Categories (100+ items) with average review below 4 | `HAVING` |
| Intermediate | 11 | Top 10 sellers by revenue and their average review | `SUM`, `ORDER BY`, `LIMIT` |
| Intermediate | 12 | Categories where freight is the largest share of price | ratio of sums |
| Intermediate | 13 | Average installments by price bucket (low / medium / high) | `CASE WHEN` buckets |
| Intermediate | 14 | Repeat customer rate | CTE, `FILTER` |
| Intermediate | 15 | Gap between estimated and actual delivery date by state | date arithmetic |

### SQL practices followed
- Orders are counted with `COUNT(DISTINCT order_id)` because one order can contain several items.
- Delivery metrics are restricted to `order_status = 'delivered'` and non-null delivery dates, so undelivered orders do not distort averages.
- Groups with fewer than 100 rows are excluded from rate comparisons (`HAVING COUNT(*) >= 100`) to avoid misleading percentages.
- The placeholder category `'Unknown'` (missing category names) is excluded from category rankings.
---

## 👤 Author

**Kunal Arya** — Aspiring Data Analyst
Skills: SQL · Python · Excel · Power BI · Tableau

*Dataset: [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle.*
