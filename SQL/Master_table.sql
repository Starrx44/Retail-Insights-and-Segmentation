/*==========================================================
        CREATE MASTER TABLE FOR POWER BI
==========================================================*/

IF OBJECT_ID('dbo.ecommerce_sales_data', 'U') IS NOT NULL
    DROP TABLE dbo.ecommerce_sales_data;
GO

SELECT
    od.id,
    od.customer_id,
    od.order_date,

    sd.base_price,
    sd.cogs,
    pd.payment_method,
    sd.sku_name,
    sd.category,

    od.qty_ordered,
    od.before_discount,
    ISNULL(od.discount_amount, 0) AS discount_amount,
    od.after_discount,

    od.is_gross,
    od.is_valid,
    od.is_net,

    CASE
        WHEN CHARINDEX('samsung', LOWER(sd.sku_name)) > 0 THEN 'Samsung'

        WHEN CHARINDEX('apple', LOWER(sd.sku_name)) > 0
          OR CHARINDEX('iphone', LOWER(sd.sku_name)) > 0
          OR CHARINDEX('macbook', LOWER(sd.sku_name)) > 0
            THEN 'Apple'

        WHEN CHARINDEX('sony', LOWER(sd.sku_name)) > 0 THEN 'Sony'

        WHEN CHARINDEX('huawei', LOWER(sd.sku_name)) > 0 THEN 'Huawei'

        WHEN CHARINDEX('lenovo', LOWER(sd.sku_name)) > 0 THEN 'Lenovo'

        ELSE 'Other'
    END AS brand

INTO dbo.ecommerce_sales_data

FROM dbo.sql_order_details AS od

LEFT JOIN dbo.sql_payment_detail AS pd
    ON od.payment_id = pd.id

LEFT JOIN dbo.sql_sku_detail AS sd
    ON od.sku_id = sd.id;
GO
