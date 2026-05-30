# Warehouse Logistics Project

## What is this project?
This project fixes two big data problems in a warehouse system and shows the clean data in a Power BI dashboard. 

The problems were:
1. **Wrong Stock Numbers:** The system showed negative numbers for stock (below zero), which is impossible.
2. **Big Delays:** Some orders took more than 28 days to ship because there was no stock.

I used SQL to clean the data and Power BI to make a nice dashboard for the manager.

---

## Files in this project
*   `master_warehouse_query.sql` - The SQL code that creates the database and cleans the data.
*   `Warehouse_Operations_Dashboard.pbix` - The Power BI dashboard.
*   `README.md` - This file with the project details.

---

## How I fixed it

### 1. SQL Layer (Data Cleaning)
I wrote a query to fix the mistakes:
*   If the stock was negative, the query changed it to `0` so the financial value is correct.
*   I created a new column called `operational_flag`. If an order took more than 7 days, it gets a label `'Out of Stock Anomaly'`. If it was fast, it gets `'Normal Operational Flow'`.

### 2. Power BI Layer (Dashboard)
I made a clean dashboard with 4 main parts:
*   **Data Quality Filter:** A button to see either the normal orders or the anomalies.
*   **Total Cleaned Stock Value:** A big card showing the real value of our stock ($12.90K).
*   **Average Days to Ship:** A chart that shows how fast each product moves.
*   **Table:** A list with all product details and stock quantities.

---

## Real Business Insights
*   **The warehouse is actually fast:** If you filter by "Normal Operational Flow", you can see that products (Asus Monitor, HP PC) ship in just **1-2 days**.
*   **Find the real bottleneck:** The big 28-day delay happens ONLY for the **Kingston SSD 1TB**. This proves the warehouse team works fine, but we just ran out of stock for this item.

---

## How to run it
1. Run the `master_warehouse_query.sql` file in PostgreSQL to create the tables and data.
2. Open the `Warehouse_Operations_Dashboard.pbix` file in Power BI Desktop to see the charts.
