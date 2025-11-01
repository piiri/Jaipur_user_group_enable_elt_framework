

create database admin_db;

select * from ADMIN_DB.CONTROL_DEV.SALES_CSV_MAPPING

select * from ADMIN_DB.CONTROL_DEV.SF_EXECUTION_LOGS

create schema  control_dev

CREATE OR REPLACE TABLE app_config (
app_name string,
    var_sch   STRING,  
    value STRING  ,
    layer string
);

create database brz_dev_db;
create schema sales_rl;

create database slv_dev_db;
create schema sales_tl;

create database gld_dev_db;
create schema sales_cl;

INSERT INTO app_config VALUES('SALES', 'ods_sales_rl','BRZ_DEV_DB.SALES_RL','BRONZE_LAYER'),
('SALES', 'ods_sales_tl','SLV_DEV_DB.SALES_TL','SILVER_LAYER'),
('SALES','ods_sales_cl','GLD_DEV_DB.SALES_CL','GOLD_LAYER');

CREATE OR REPLACE TABLE control_table_sales_query (
    mapping_csv_table STRING,
    table_name string,
    process_flag integer,
    process_start_date TIMESTAMP,
    process_end_date TIMESTAMP
);

CREATE OR REPLACE TABLE admin_db.control_dev.sf_execution_logs (
    pipeline_name STRING,
    run_id STRING,
    status STRING,
    message STRING,
    log_ts TIMESTAMP
);


CREATE OR REPLACE TABLE admin_db.control_dev.sales_csv_mapping (
    destination_schema_name string,
    destination_table_name STRING,
    sql_file_name STRING,
    sql_file_path STRING,
    app_name STRING,
    control_table_name string
);

INSERT INTO admin_db.control_dev.sales_csv_mapping (
destination_schema_name,
    destination_table_name, 
    sql_file_name, 
    sql_file_path, 
    app_name,
    control_table_name
) VALUES (
    'SALES_TL',
    'SALES_TRANSFORMED',
    'SQ_13_sales_tl.sql',
    '/sales/sales_tl',
    'SALES',
    'CONTROL_TABLE_SALES_QUERY'
),
 (
    'SALES_CL',
    'SALES_SUMMARY',
    'SQ_103_sales_cl.sql',
    '/sales/sales_cl',
    'SALES',
    'CONTROL_TABLE_SALES_QUERY'
);