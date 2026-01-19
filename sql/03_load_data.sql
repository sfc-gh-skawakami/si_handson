use role sysadmin;
use snowflake_si_handson.public;

-- GITからデータファイルをステージへ持ってくる
COPY FILES INTO @raw_data FROM @SI_GIT_REPOSITORY/branches/private_260120/data;

ls @raw_data;

-- テーブルへデータをロードする
COPY INTO SNOWFLAKE_SI_HANDSON.PUBLIC.ELECTRONICS_CUSTOMER_PURCHASES from @raw_data files = ('data/electronics_customer_purchases.csv');
COPY INTO SNOWFLAKE_SI_HANDSON.PUBLIC.PRODUCT_PERFORMANCE_METRICS from @raw_data files = ('data/product_performance_metrics.csv');
COPY INTO SNOWFLAKE_SI_HANDSON.PUBLIC.PRODUCT_REVIEWS_CHUNKS from @raw_data files = ('data/product_reviews_chunks.csv');