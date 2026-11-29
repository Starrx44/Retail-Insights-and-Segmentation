/*==========================================================
        CUSTOMER SEGMENTATION DATASET FOR MACHINE LEARNING
==========================================================

Objective:
Create a customer-level dataset for segmentation and
machine learning by aggregating purchase behavior.

Features:
1. Days from customer registration to first order
2. Days between first and last purchase
3. Total units purchased
4. Total amount spent
==========================================================*/

WITH customer_transactions AS
(
    SELECT
        esd.customer_id,
        cd.registered_date,
        esd.order_date,
        esd.qty_ordered,
        esd.after_discount

    FROM dbo.ecommerce_sales_data AS esd
    LEFT JOIN dbo.sql_customer_detail AS cd
    ON esd.customer_id = cd.id
    WHERE esd.is_valid = 1
)

SELECT
    customer_id,
    DATEDIFF(DAY,MIN(registered_date),MIN(order_date)) AS registration_to_first_order,
    DATEDIFF(DAY,MIN(order_date),MAX(order_date)) AS customer_lifespan,
    SUM(qty_ordered) AS total_units_purchased,
    SUM(after_discount) AS total_spent

INTO dbo.ml_data
FROM customer_transactions
GROUP BY customer_id;
