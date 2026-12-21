USE ROLE dbt_role;
USE WAREHOUSE dbt_wh;
USE DATABASE DBT_DB;
USE SCHEMA DBT_SCHEMA;

-- 1. View Fact Orders (Trang 1: Executive Overview)
CREATE OR REPLACE VIEW dbt_db.dbt_schema.vw_pbi_orders AS
SELECT
    order_key,
    customer_key,
    status_code,
    order_date,
    total_price,
    gross_item_sales_amount,
    ABS(item_discount_amount) AS item_discount_amount,
    gross_item_sales_amount - ABS(item_discount_amount) AS net_item_sales_amount
FROM dbt_db.dbt_schema.fct_orders
WHERE order_date IS NOT NULL;

-- 2. View Order Items (Trang 2: Product & Discount Deep-Dive)
CREATE OR REPLACE VIEW dbt_db.dbt_schema.vw_pbi_order_items AS
SELECT
    i.order_item_key,
    i.order_key,
    i.customer_key,
    i.order_date,
    i.part_key,
    i.line_number,
    s.quantity,
    i.extended_price,
    s.discount_percentage,
    s.tax_rate,
    ABS(i.item_discount_amount) AS item_discount_amount
FROM dbt_db.dbt_schema.int_order_items i
LEFT JOIN dbt_db.dbt_schema.stg_tpch_line_items s
    ON i.order_item_key = s.order_item_key;

-- 3. View Dim Date (Bảng lịch chuẩn Time Intelligence, không nhảy ngày)
CREATE OR REPLACE VIEW dbt_db.dbt_schema.vw_pbi_date AS
WITH bounds AS (
    SELECT
        MIN(order_date) AS min_date,
        MAX(order_date) AS max_date
    FROM dbt_db.dbt_schema.fct_orders
),
dates AS (
    SELECT
        DATEADD(day, ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1, b.min_date) AS date_day
    FROM bounds b,
         TABLE(GENERATOR(ROWCOUNT => 5000))
)
SELECT
    d.date_day AS date_key,
    YEAR(d.date_day) AS year_num,
    QUARTER(d.date_day) AS quarter_num,
    'Q' || QUARTER(d.date_day) || ' ' || YEAR(d.date_day) AS quarter_label,
    YEAR(d.date_day) * 10 + QUARTER(d.date_day) AS year_quarter_sort,
    TO_CHAR(d.date_day, 'YYYY-MM') AS year_month
FROM dates d
CROSS JOIN bounds b
WHERE d.date_day <= b.max_date
ORDER BY d.date_day;