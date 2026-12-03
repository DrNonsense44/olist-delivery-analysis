# Olist Delivery Analysis

An SQL practice project exploring delivery performance in the Brazilian E-Commerce Public Dataset by Olist. The initial analyses examine how often orders arrive after the estimated delivery date. The project also uses SQL and Power BI to explore sales growth and historical peaks in order volume.

## Setup

1. Download the [Olist dataset from Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) and extract the CSV files into `data/raw/`.
2. Open a PostgreSQL connection in DBeaver and run [sql/setup.sql](sql/setup.sql) to create the `raw.orders` table.
3. In DBeaver, right-click `raw.orders` and choose **Import Data**. Select `data/raw/olist_orders_dataset.csv`, use the first row as column names, and map the columns by name. Import into an empty table to avoid duplicate order IDs.

Each row in `raw.orders` represents one order. The raw CSV files are kept locally and ignored by Git.

### Power BI

Open [powerbi/OlistQ07.pbip](powerbi/OlistQ07.pbip) in Power BI Desktop. The business task and report pages are described under **Q07** below.

The model imports query results from PostgreSQL at `localhost:5432`, database `olist`, with tables `raw.orders` and `raw.order_items`. Refresh the report to load data; enter PostgreSQL credentials through Power BI if prompted. Save the project after refreshing to retain data locally.

The source queries are [monthly](sql/q07_monthly_product_sales.sql), [peak days by year and metric](sql/q07_peak_days_by_year_and_metric.sql), and [yearly](sql/q07_yearly_sales_comparison.sql). Each is imported as a separate aggregated table; no relationships between these tables are required. Peak months are calculated from the monthly results. Average order value is calculated as total product sales divided by total orders, not as a sum or an unweighted average of source averages.

The local data cache and machine-specific settings (`.pbi/`) and `.pbix` exports are excluded from Git. Do not store passwords in project files.


## Order Status and Delivery Performance

### Q01. Order Status Breakdown

**Question:** How many orders are in each status?

**Answer:** Delivered: 96,478; shipped: 1,107; canceled: 625; unavailable: 609;
invoiced: 314; processing: 301; created: 5; approved: 2.

![Order counts by status](assets/q01_order_status_breakdown.png)

### Q02. Missing Delivery Dates

**Question:** How many orders marked as delivered are missing the actual or estimated delivery date?

**Answer:** Eight orders were missing a delivery date. In all eight cases, the actual delivery date was missing.

### Q03. Average Delivery Time

**Question:** How many calendar days passed on average between purchase and delivery?

**Answer:** Delivery took an average of 12.50 calendar days across 96,470 orders with a recorded delivery date.

### Q04. Total Late Deliveries

**Question:** How many delivered orders arrived after their estimated delivery date?

**Answer:** 6,534 orders arrived after their estimated delivery date.

### Q05. Late Deliveries by Purchase Month

**Question:** Which purchase months had the most late deliveries?

**Answer:** March 2018 had the most late deliveries (1,328), followed by February 2018 (926) and November 2017 (904).

![Late order counts by purchase month](assets/q05_late_deliveries_by_purchase_month.png)

## Sales & Customer Demand

### Q06. Delivered Orders by Customer State

**Question:** How many delivered orders were placed in each customer state?

**Answer:** Of **96,478** delivered orders across all **27** states, São Paulo (SP) accounted for **40,501**, followed by Rio de Janeiro (RJ) with **12,350** and Minas Gerais (MG) with **11,354**.

**SQL:** [Delivered orders by customer state](sql/q06_delivered_orders_by_customer_state.sql)

### Q07. Sales Growth and Peak Order Volumes

**Question:** Which periods require additional preparation for order processing, and which historical volumes can serve as workload reference points?

**Business task:** Examine whether higher product sales reflect more orders or more expensive purchases, and identify peak months and days. The purpose is to support preparation for high-volume periods without assuming that the month with the highest sales also has the highest order volume or the busiest individual day.

The analysis covers:

- Monthly delivered orders, item counts, product sales excluding freight, and average product value per order.
- Separate monthly and daily maxima for orders, items, and product sales within each year, retaining all tied dates. Daily peaks are searched across the entire selected period, not just within a peak month.
- A comparison of January–August 2017 and January–August 2018 to distinguish volume growth from changes in average order value.

**Analysis sequence:**

1. [Monthly product sales](sql/q07_monthly_product_sales.sql) — establish the monthly trend and identify peak months by orders, items, and product sales.
2. [Peak days by year and metric](sql/q07_peak_days_by_year_and_metric.sql) — find daily maxima across each year's selected period, independently of the peak months, retaining all ties.
3. [Yearly sales comparison](sql/q07_yearly_sales_comparison.sql) — compare January–August in both years to assess whether growth came from order volume or average product value per order.

The scripts can be run independently; this order describes the investigation rather than a technical dependency.

**Answer:** Between the comparable eight-month periods, delivered orders grew by **139.94%** and product sales by **141.13%**, while average product value per order increased by only **0.49%**. Growth was therefore primarily volume-driven. November 2017 led all three monthly metrics; in January–August 2018, January led orders and items, while May led product sales. The largest daily order counts were **1,147 on 24 November 2017** and **363 on both 7 May and 6 August 2018**.

**Business implications:**

- **Plan monthly volumes and daily peaks separately.** A month with the most orders does not necessarily contain the busiest day. Use monthly totals as a volume reference and daily maxima as historical scenarios for checking readiness for short-term surges.
- **Do not use sales value alone as a workload proxy.** In January–August 2018, January led monthly orders and items, while May led product sales. Orders and items describe different aspects of processing volume; sales describe monetary value.
- **Account for volume-driven growth.** Orders increased by 139.94% while average product value per order was nearly unchanged. Preparation should therefore focus on the ability to handle more orders and items, rather than assuming that sales growth only reflects more expensive purchases.
- **Validate capacity before assigning resources.** Historical marketplace-wide peaks are not forecasts or workloads for a single warehouse. Staffing and carrier-capacity decisions require seller-level volumes, processing times, available resources, and an updated demand forecast.

**Power BI report:** [OlistQ07.pbip](powerbi/OlistQ07.pbip)

1. **Monthly overview** — sales and order-volume trends from January 2017 through August 2018.
2. **Peak months and days** — six charts showing separate maxima by year and metric, with dates and values.
3. **Year comparison** — January–August totals, average order values, and percentage changes.

#### Monthly overview

![Power BI monthly overview showing delivered orders, items, product sales, and average product value per order](assets/q07_monthly_overview.png)

#### Peak months and days

![Power BI comparison of peak months and days by orders, items, and product sales, including tied daily maxima](assets/q07_peak_months_and_days.png)

#### Year comparison

![Power BI comparison of January–August 2017 and 2018, including order volumes, product sales, and growth rates](assets/q07_year_comparison.png)

**Scope and limitations:** Only delivered orders with matching order-item records are included; periods are based on purchase dates. Peak searches cover the full year 2017 and January–August 2018, so the peaks are not a like-for-like annual comparison. Product sales are not Olist's own revenue or profit. These historical volumes are not a forecast or a staffing calculation: processing times, available capacity, and future demand are not provided.
