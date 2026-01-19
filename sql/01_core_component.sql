// Step0: コンテキスト設定
USE ROLE accountadmin;

-- migrate to new intelligence
CREATE SNOWFLAKE INTELLIGENCE IF NOT EXISTS SNOWFLAKE_INTELLIGENCE_OBJECT_DEFAULT;
ALTER DATABASE IF EXISTS SNOWFLAKE_INTELLIGENCE rename to old_ingelligence;

-- Enable Cross region inference (required to use claude-4-sonnet)
ALTER ACCOUNT SET CORTEX_ENABLED_CROSS_REGION = 'AWS_US';

// Step1: オブジェクトの作成 //
USE ROLE sysadmin;
--------- Create Database ---------
CREATE DATABASE IF NOT EXISTS snowflake_si_handson;

-- CREATE WAREHOUSE
CREATE WAREHOUSE IF NOT EXISTS si_handson_wh
  WAREHOUSE_SIZE = 'X-SMALL'
  WAREHOUSE_TYPE = 'STANDARD'
  AUTO_SUSPEND = 300
  AUTO_RESUME = TRUE
	INITIALLY_SUSPENDED = TRUE
  COMMENT = 'si_handson_wh'
;


-- Creaate File Format
CREATE OR REPLACE FILE FORMAT csv_ff
  TYPE = CSV
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'  
;

-- Stageの作成
CREATE STAGE IF NOT EXISTS raw_data
  FILE_FORMAT = (FORMAT_NAME='csv_ff')
  ENCRYPTION = (TYPE = 'SNOWFLAKE_SSE')
  DIRECTORY = (ENABLE = TRUE)
;

-- GIT連携のため、API統合を作成する
USE ROLE accountadmin;

-- CREATE API INTEGRATION IF NOT EXISTS SI_GIT_INTEGRATION
CREATE OR REPLACE API INTEGRATION SI_GIT_INTEGRATION
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/sfc-gh-skawakami/si_handson.git')
  ENABLED = TRUE;

-- -- GIT統合の作成
CREATE OR REPLACE GIT REPOSITORY SI_GIT_REPOSITORY
  API_INTEGRATION = SI_GIT_INTEGRATION
  ORIGIN = 'https://github.com/sfc-gh-skawakami/si_handson.git';
