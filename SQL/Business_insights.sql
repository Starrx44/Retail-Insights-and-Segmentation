/*==========================================================
                E-COMMERCE SALES ANALYSIS
==========================================================*/

/*==========================================================
1. Preview Tables
==========================================================*/

SELECT *
FROM dbo.sql_customer_detail;
GO

SELECT *
FROM dbo.sql_order_details;
GO

SELECT *
FROM dbo.sql_payment_detail;
GO

SELECT *
FROM dbo.sql_sku_detail;
GO


/*==========================================================
2. Join Customer & Order Details
==========================================================*/

SELECT
    od.id,
    od.customer_id,
    cd.registered_date,
    od.qty_ordered
FROM dbo.sql_order_details AS od
LEFT JOIN dbo.sql_customer_detail AS cd
    ON od.customer_id = cd.id;
GO


/*==========================================================
Question 1
Highest Monthly Transaction Value (2021)
==========================================================*/

SELECT
    MONTH(order_date) AS month_number,
    SUM(after_discount) AS total_transaction
FROM dbo.sql_order_details
WHERE YEAR(order_date) = 2021
    AND is_valid = 1
GROUP BY MONTH(order_date)
ORDER BY total_transaction DESC;
GO


/*==========================================================
Question 2
Highest Revenue Generating Category (2022)
==========================================================*/

SELECT
    sd.category,
    SUM(od.after_discount) AS total_transaction
FROM dbo.sql_order_details AS od
LEFT JOIN dbo.sql_sku_detail AS sd
    ON od.sku_id = sd.id
WHERE YEAR(od.order_date) = 2022
    AND od.is_valid = 1
GROUP BY sd.category
ORDER BY total_transaction DESC;
GO


/*==========================================================
Question 3
Compare Category Revenue (2021 vs 2022)
==========================================================*/

WITH sales_2021 AS
(
    SELECT
        sd.category,
        SUM(od.after_discount) AS sales_2021
    FROM dbo.sql_order_details AS od
    LEFT JOIN dbo.sql_sku_detail AS sd
        ON od.sku_id = sd.id
    WHERE YEAR(od.order_date) = 2021
        AND od.is_valid = 1
    GROUP BY sd.category
),
sales_2022 AS
(
    SELECT
        sd.category,
        SUM(od.after_discount) AS sales_2022
    FROM dbo.sql_order_details AS od
    LEFT JOIN dbo.sql_sku_detail AS sd
        ON od.sku_id = sd.id
    WHERE YEAR(od.order_date) = 2022
        AND od.is_valid = 1
    GROUP BY sd.category
)
SELECT
    s21.category,
    s21.sales_2021,
    s22.sales_2022,
    (s22.sales_2022 - s21.sales_2021) AS difference_value,

    CASE
        WHEN s22.sales_2022 > s21.sales_2021
            THEN 'Increased'
        ELSE 'Decreased'
    END AS status

FROM sales_2021 AS s21
LEFT JOIN sales_2022 AS s22
    ON s21.category = s22.category;
GO


/*==========================================================
Question 4
Top 5 Payment Methods (2022)
==========================================================*/

SELECT TOP 5
    pd.payment_method,
    COUNT(DISTINCT od.id) AS total_orders
FROM dbo.sql_order_details AS od
LEFT JOIN dbo.sql_payment_detail AS pd
    ON od.payment_id = pd.id
WHERE YEAR(od.order_date) = 2022
    AND od.is_valid = 1
GROUP BY pd.payment_method
ORDER BY total_orders DESC;
GO


/*==========================================================
Question 5
Rank Top Brands by Transaction Value
==========================================================*/

WITH product_sales AS
(
    SELECT
        CASE
            WHEN LOWER(sd.sku_name) LIKE '%samsung%' THEN 'Samsung'
            WHEN LOWER(sd.sku_name) LIKE '%apple%' 
              OR LOWER(sd.sku_name) LIKE '%iphone%' 
              OR LOWER(sd.sku_name) LIKE '%macbook%' THEN 'Apple'
            WHEN LOWER(sd.sku_name) LIKE '%sony%' THEN 'Sony'
            WHEN LOWER(sd.sku_name) LIKE '%huawei%' THEN 'Huawei'
            WHEN LOWER(sd.sku_name) LIKE '%lenovo%' THEN 'Lenovo'
            ELSE 'Other'
        END AS product_name,

        SUM(od.after_discount) AS transaction_value

    FROM dbo.sql_order_details AS od
    LEFT JOIN dbo.sql_sku_detail AS sd
        ON od.sku_id = sd.id
    WHERE od.is_valid = 1
    GROUP BY
        CASE
            WHEN LOWER(sd.sku_name) LIKE '%samsung%' THEN 'Samsung'
            WHEN LOWER(sd.sku_name) LIKE '%apple%' 
              OR LOWER(sd.sku_name) LIKE '%iphone%' 
              OR LOWER(sd.sku_name) LIKE '%macbook%' THEN 'Apple'
            WHEN LOWER(sd.sku_name) LIKE '%sony%' THEN 'Sony'
            WHEN LOWER(sd.sku_name) LIKE '%huawei%' THEN 'Huawei'
            WHEN LOWER(sd.sku_name) LIKE '%lenovo%' THEN 'Lenovo'
            ELSE 'Other'
        END
)
SELECT
    product_name,
    transaction_value
FROM product_sales
WHERE product_name <> 'Other'
ORDER BY transaction_value DESC;
GO
