# Retail Sales Analysis

An end-to-end analysis of a retail store's sales data: a four-table SQLite database, ten SQL queries, a Python (pandas) analysis with RFM customer segmentation and a three-month revenue forecast, an Excel report with pivot tables and charts, and a Power BI dashboard.

Final project for the Instant Data Analysis course, built to answer four questions a store owner could not answer from the raw data:

1. Which category brings in the most revenue, and what is the risk of depending on it?
2. Which customer segment brings in the most revenue: New, Regular or VIP?
3. What does revenue look like over two years, and is there a trend?
4. How many orders actually turn into revenue, and how many are returned or cancelled?

## Dataset

The data is synthetic. It was generated with Python (Faker) so the project could be built without a real customer dataset, which the brief required. No real people or real sales are represented.

| Table | Rows | Columns |
| --- | --- | --- |
| `customers` | 300 | customer_id, full_name, city (8 governorates), signup_date, segment (Regular / VIP / New) |
| `products` | 20 | product_id, product_name, category (6 categories), unit_price |
| `orders` | 1,500 | order_id, customer_id, order_date (Nov 2024 - Nov 2026), payment_method, status (Completed / Returned / Cancelled) |
| `order_items` | 3,671 | order_item_id, order_id, product_id, quantity, unit_price, discount |

Revenue is computed the same way everywhere in the project:

```
revenue = quantity * unit_price * (1 - discount / 100)
```

## Database design

`schema.sql` creates the four tables with primary and foreign keys:

```
customers 1---* orders 1---* order_items *---1 products
```

`retail_erd.png` is the entity-relationship diagram (drawn on dbdiagram.io).

![Entity-relationship diagram](retail_erd.png)

## Approach

1. **Schema and ERD.** Four linked tables covering the sale from customer to product, so every number in the report can be traced back to a row.
2. **Data generation.** Python and Faker, with a fixed seed, loaded into SQLite (`retail_project/retail.db`) and exported as four CSVs.
3. **SQL.** Ten queries in `queries.sql`: total revenue, revenue by category, by segment, by month, by order status, completed revenue only, top five products, average order value, revenue by payment method, and the top ten customers by revenue.
4. **Data quality check in pandas.** 3,671 rows, no missing values, no duplicate rows. Dates parsed, empty discounts filled with 0, rows with a quantity or price of zero or less dropped (there were none).
5. **Descriptive analysis.** Revenue by category, product, customer segment, month and payment method, each with a short written read-out of what it means.
6. **RFM segmentation.** Recency, Frequency and Monetary value per customer, each cut into five buckets with `qcut` and scored 1-5, then mapped to named segments.
7. **Revenue trend and forecast.** Simple linear regression on 24 complete months (Nov 2024 excluded, it is a four-day partial month) plus a three-month forecast.
8. **Excel report.** `sales_flat.xlsx` with a Key Findings sheet first, then pivot tables and charts for category, segment and monthly revenue.
9. **Power BI dashboard.** `sales_dashboard.pbix`: revenue trend, category and product breakdowns, segment and payment-method visuals with slicers.
10. **Documentation.** Four pages in Arabic: the problem, the database design, the queries and the key findings.

## Key results

- **Total revenue: 17,449,893.50 EGP** across 3,671 order lines. 915 orders completed for 10.63M EGP; 312 were returned (3.66M) and 273 cancelled (3.16M).
- **Electronics dominates: 14.58M EGP, about 83.5% of revenue.** The laptop alone is about 9M and the smartphone about 4.1M, so two products carry most of the business. That concentration is the main risk in the data: a supply problem on either product hits the whole store.
- **Segments are close:** Regular 514 orders / 6.48M EGP, VIP 480 / 5.53M, New 506 / 5.44M.
- **Payment methods are evenly split:** Visa 26.5%, cash 25.3%, credit card 24.6%, Instapay 23.6%. No single method dominates, so all four need to keep working.
- **Monthly revenue is flat, not declining.** It ranges from 423k to 1.02M EGP, averages 723.5k, and peaks in April 2026. The regression slope is -782 EGP per month, under 0.1% of the monthly average.
- **Forecast:** roughly 713k EGP per month for December 2026 to February 2027.
- **RFM:** Champions are 37 customers but 24.3% of revenue; At Risk is 54 customers and 23.1% of revenue.

## Visuals

![Retail sales overview](dashboard_preview.png)

*Static chart set generated from `retail_project/retail.db` for this README: the headline numbers, monthly revenue, revenue by category and revenue by segment. The interactive version is `sales_dashboard.pbix`, which needs Power BI Desktop.*

![Key Findings sheet](excel_key_findings.png)

*The Key Findings sheet that opens `sales_flat.xlsx`: the headline numbers, what they mean, and what to do next.*

## Tools

SQLite, Python 3 (pandas, numpy, matplotlib, Faker), Excel (pivot tables, charts), Power BI Desktop, dbdiagram.io for the ERD.

## Files

```
Retail_Sales_Project.ipynb                  notebook: generation, cleaning, analysis, RFM, forecast
schema.sql                                  table definitions and keys
queries.sql                                 the 10 SQL queries
retail_erd.png                              entity-relationship diagram
retail_project/retail.db                    SQLite database (the reference dataset)
retail_project/*.csv                        the same data as CSV exports
sales_flat.xlsx                             Excel report: Key Findings, Category, Segment, Monthly
sales_dashboard.pbix                        Power BI dashboard
dashboard_preview.png                       static chart set generated from retail.db (shown above)
excel_key_findings.png                      the Key Findings sheet from the Excel report
Retail_Sales_Project_Documentation.pdf      four-page documentation (Arabic)
Retail_Sales_Project_Documentation.docx     same document, editable
```

## How to run

**SQL.** Against the SQLite database:

```bash
sqlite3 retail_project/retail.db < queries.sql
```

**Notebook.** Open `Retail_Sales_Project.ipynb` in Jupyter or Colab and run the cells top to bottom, except the data-generation cells.

**Important:** the generation cells rebuild the dataset from scratch. They will produce different data and different numbers, even with the seed fixed. If you want the figures in this README and in the report to match, do not re-run them: the files in `retail_project/` are the reference dataset.

**Excel and Power BI.** Open `sales_flat.xlsx` directly. Open `sales_dashboard.pbix` in Power BI Desktop; it is connected to `sales_flat.xlsx`, so keep both files in the same folder.

## One note on the data

The first version had 703 orders dated before the customer's signup date. That was fixed by shifting the signup dates forward, not the order dates, so revenue and every downstream figure stayed exactly the same. There are now zero orders before their customer's registration.
