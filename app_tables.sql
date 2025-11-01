USE DATABASE BRZ_DEV_DB;
USE SCHEMA SALES_RL;

CREATE OR REPLACE TABLE SALES_RAW (
    order_id STRING,
    customer_id STRING,
    product_name STRING,
    category STRING,
    quantity STRING,
    price STRING,
    discount_pct STRING,
    order_date STRING,
    payment_method STRING,
    delivery_status STRING
);

INSERT INTO SALES_RAW VALUES
('A1001', 'C001', 'Apple iPhone 15', 'Mobiles', '1', '79999', '10', '2025-10-10', 'Credit Card', 'Delivered'),
('A1002', 'C002', 'Samsung TV 43"', 'Electronics', '1', '34999', '5', '2025-10-11', 'UPI', 'Delivered'),
('A1003', 'C003', 'Boat Airdopes 161', 'Audio', '2', '1299', '20', '2025/10/11', 'Debit Card', 'Pending'),
('A1004', 'C004', 'T-Shirt - Puma', 'Fashion', '3', '899', '', '10-12-2025', 'UPI', 'Delivered'),
('A1005', 'C005', 'Apple iPhone 15', 'MOBILES', '1', '80000', '15', '2025-10-12', 'Credit Card', NULL);

USE DATABASE SLV_DEV_DB;
USE SCHEMA SALES_TL;

CREATE OR REPLACE TABLE SALES_TRANSFORMED (
    order_id STRING,
    customer_id STRING,
    product_name STRING,
    category STRING,
    quantity INT,
    price FLOAT,
    discount_pct FLOAT,
    total_amount FLOAT,
    order_date DATE,
    payment_method STRING,
    delivery_status STRING,
    current_processed_dt TIMESTAMP
);

USE DATABASE GLD_DEV_DB;
USE SCHEMA SALES_CL;

CREATE OR REPLACE TABLE SALES_SUMMARY (
    category STRING,
    total_orders INT,
    total_quantity INT,
    total_revenue FLOAT,
    avg_discount FLOAT,
    top_payment_method STRING,
    refreshed_at TIMESTAMP
);
