Set app='SALES';
set query_tag = (select $app ||'SALES_TL1_PIPELINE');
alter session set query_tag=$query_tag;

DECLARE
  v_warehouse_name STRING;
BEGIN
  v_warehouse_name := 'DEV_WH';

  IF (v_warehouse_name IS NOT NULL AND v_warehouse_name <> '') THEN
    EXECUTE IMMEDIATE 'USE WAREHOUSE ' || v_warehouse_name;
  ELSE
    EXECUTE IMMEDIATE 'USE WAREHOUSE CUSTOM_WH';
  END IF;
END;

SET destination_table_name ='sales_transformed';
SET destination_schema_name ='sales_tl';
SET pipeline_name = 'SALES_TL1_PIPELINE';
SET run_id = 'run1';
SET sql_file_path =  '/sales/sales_tl'; 
SET sql_file_name =  'SQ_13_sales_tl.sql';
SET control_table_name= 'control_table_sales_query';


--Block to get key value pairs to be used in sql query
DECLARE
  -- Cursor to fetch configuration details for the given app
  cur_app_config CURSOR FOR 
    SELECT * 
    FROM admin_db.control_dev.app_config 
    WHERE app_name = $app;
BEGIN
  -- Loop through each record and set session variables dynamically
  FOR record IN cur_app_config DO
    EXECUTE IMMEDIATE 
      'SET ' || record.var_sch || ' = ''' || record.value || '''';
  END FOR;
END;

DECLARE
    v_message STRING;
BEGIN
    MERGE INTO IDENTIFIER($control_table_name) AS tgt
    USING (
        SELECT 
            $sql_file_path AS mapping_csv_table,
            $destination_table_name AS table_name,
            NULL AS process_flag,
            NULL AS process_start_date,
            NULL AS process_end_date
    ) AS src
    ON tgt.table_name = src.table_name
    WHEN NOT MATCHED THEN
        INSERT (mapping_csv_table, table_name, process_flag, process_start_date, process_end_date)
        VALUES (src.mapping_csv_table, src.table_name, src.process_flag, src.process_start_date, src.process_end_date);

    v_message := 'Control table entry verified or created for ' || $destination_table_name;
    RETURN v_message;

EXCEPTION
    WHEN OTHER THEN
        v_message := 'Error initializing control table: ' || SQLERRM;
        INSERT INTO admin_db.control_dev.sf_execution_logs
            (pipeline_name, run_id, status, message, log_ts)
        VALUES (
            $pipeline_name,
            $run_id,
            'FAILED',
            :v_message,
            CURRENT_TIMESTAMP
        );
END;


--USE DATABASE admin_db;
--USE SCHEMA control_dev;

DECLARE
    v_start_time TIMESTAMP := CURRENT_TIMESTAMP();
    update_query text;
BEGIN
    -----------------------------------------------------------------
    -- Step 1: Mark start in control table
    -----------------------------------------------------------------
    UPDATE IDENTIFIER($control_table_name)
SET 
    process_flag = NULL,
    process_start_date = CURRENT_TIMESTAMP(),
    process_end_date = NULL
WHERE table_name = $destination_table_name;

    -----------------------------------------------------------------
    -- Step 2: Execute SQL file from internal stage
    -----------------------------------------------------------------
    LET query := 'EXECUTE IMMEDIATE FROM @admin_db.control_dev.int_stg' 
                 || $sql_file_path || '/' || $sql_file_name;

    EXECUTE IMMEDIATE :query;

    -----------------------------------------------------------------
    -- Step 3: On success, log and update control table
    -----------------------------------------------------------------
    LET v_end_time := CURRENT_TIMESTAMP();
    LET v_status_flag := 1;
    LET v_message := 'SQL executed successfully.';

    INSERT INTO admin_db.control_dev.sf_execution_logs
        (pipeline_name, run_id, status, message, log_ts)
    VALUES (
        $pipeline_name,
        $run_id,
        'SUCCESS',
        :v_message,
        :v_end_time
    );

 UPDATE IDENTIFIER($control_table_name)
SET 
    process_flag = 1,
    process_start_date = CURRENT_TIMESTAMP(),
    process_end_date = NULL
WHERE table_name = $destination_table_name;


EXCEPTION
    WHEN OTHER THEN
        -----------------------------------------------------------------
        -- Step 4: On failure, capture and log error
        -----------------------------------------------------------------
        LET v_end_time := CURRENT_TIMESTAMP();
        LET v_status_flag := 0;
        LET v_message := 'SQLSTATE=' || SQLSTATE || '; MSG=' || SQLERRM;

        INSERT INTO admin_db.control_dev.sf_execution_logs
            (pipeline_name, run_id, status, message, log_ts)
        VALUES (
            $pipeline_name,
            $run_id,
            'FAILED',
            :v_message,
            :v_end_time
        );

       
  UPDATE IDENTIFIER($control_table_name)
SET 
    process_flag = :v_status_flag,
    process_end_date = CURRENT_TIMESTAMP()
WHERE table_name = $destination_table_name;


END;


select * from  SLV_DEV_DB.SALES_TL.CONTROL_TABLE_SALES_QUERY;

select * from ADMIN_DB.CONTROL_DEV.SF_EXECUTION_LOGS





