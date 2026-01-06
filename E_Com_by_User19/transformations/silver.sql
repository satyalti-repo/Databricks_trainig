

CREATE OR REFRESH STREAMING TABLE satya_silver.sales_cleaned
(
  CONSTRAINT valid_order_id EXPECT (order_id IS NOT NULL) ON VIOLATION DROP ROW
)
AS
SELECT DISTINCT * EXCEPT (discount_amount, order_date)
FROM STREAM(satya_bronze.sales);



-- Create and populate the target table.
CREATE OR REFRESH STREAMING TABLE satya_silver.product_scd1;

CREATE FLOW product_flow AS AUTO CDC INTO
  satya_silver.product_scd1
FROM
  stream(satya_bronze.products)
KEYS
  (product_id)
APPLY AS DELETE WHEN
  operation = "DELETE"
APPLY AS TRUNCATE WHEN
  operation = "TRUNCATE"
SEQUENCE BY
  seqNum
COLUMNS * EXCEPT
  (operation, seqNum,product_price)
STORED AS
  SCD TYPE 1;


CREATE OR REFRESH STREAMING TABLE satya_silver.customers_scd2;

CREATE FLOW customer_flow AS AUTO CDC INTO
  satya_silver.customers_scd2
FROM
  stream(satya_bronze.customers)
KEYS
  (customer_id)
APPLY AS DELETE WHEN
  operation = "DELETE"
SEQUENCE BY
  sequenceNum
COLUMNS * EXCEPT
  (operation, sequenceNum,customer_city,customer_email)
STORED AS
  SCD TYPE 2;