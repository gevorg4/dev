#!/bin/bash
set -e
MYSQL_CMD_WITH_PASS="mysql -h ${SR_HOST} -P ${SR_PORT} -u ${SR_USER} -p${SR_PASSWORD} --ssl=0"

echo "Ожидание доступности StarRocks..."
until ${MYSQL_CMD_WITH_PASS} -e ";" 2>/dev/null; do
    echo "StarRocks ещё не готов. Ждём 5 секунд..."
    sleep 5
done

# Выполнение SQL-скриптов
${MYSQL_CMD_WITH_PASS} <<-EOSQL
    CREATE EXTERNAL CATALOG IF NOT EXISTS 'demo'
    COMMENT "External catalog to Apache Iceberg on MinIO"
    PROPERTIES
    (
        "type"="iceberg",
        "iceberg.catalog.type"="rest",
        "iceberg.catalog.uri"="http://${ICEBERG_HOST}:${ICEBERG_PORT}",
        "iceberg.catalog.warehouse"="${SR_BUCKET_ICEBERG_NAME}",
        "aws.s3.access_key"="${MINIO_ROOT_USER}",
        "aws.s3.secret_key"="${MINIO_ROOT_PASSWORD}",
        "aws.s3.endpoint"="http://${MINIO_HOST}:${MINIO_PORT_API}",
        "aws.s3.enable_path_style_access"="true",
        "client.factory"="com.starrocks.connector.iceberg.IcebergAwsClientFactory"
    );
    SET CATALOG demo;
EOSQL

${MYSQL_CMD_WITH_PASS} <<-EOSQL
    SET CATALOG demo;
    CREATE DATABASE IF NOT EXISTS rzdm_test;
    USE rzdm_test;

    CREATE USER IF NOT EXISTS 'rzdm_test' IDENTIFIED BY '${RZDM_PASSWORD}';
    SET PASSWORD FOR 'rzdm_test' = PASSWORD('${RZDM_PASSWORD}');

    GRANT ALL PRIVILEGES ON rzdm_test.* TO 'rzdm_test';
    GRANT ALL ON DATABASE rzdm_test TO rzdm_test;

    GRANT ALL ON ALL TABLES IN DATABASE rzdm_test TO rzdm_test;
    -- GRANT ALL ON ALL VIEWS IN DATABASE rzdm_test TO rzdm_test;
    -- GRANT ALL ON ALL MATERIALIZED VIEWS IN DATABASE rzdm_test TO rzdm_test;
    -- GRANT ALL ON ALL FUNCTIONS IN DATABASE rzdm_test TO rzdm_test;

    GRANT ALTER, DROP ON DATABASE rzdm_test TO rzdm_test;

    GRANT CREATE TABLE ON DATABASE rzdm_test TO rzdm_test;
    GRANT CREATE VIEW ON DATABASE rzdm_test TO rzdm_test;
    GRANT CREATE MATERIALIZED VIEW ON DATABASE rzdm_test TO rzdm_test;
    GRANT CREATE FUNCTION ON DATABASE rzdm_test TO rzdm_test;

    SET GLOBAL enable_profile = true;
    SET GLOBAL big_query_profile_threshold = '30s';
    SET GLOBAL runtime_profile_report_interval = 30;

    SET GLOBAL enable_spill = true;
    SET GLOBAL spill_mode = 'auto';

    SET GLOBAL enable_scan_datacache=true;
    SET GLOBAL enable_file_metacache=true;
    SET GLOBAL enable_datacache_io_adaptor=true;
    SET GLOBAL enable_datacache_async_populate_mode=true;

    SET GLOBAL enable_pipeline_engine=true;
    SET GLOBAL enable_query_cache=true;
    SET GLOBAL query_cache_entry_max_bytes=4194304;
    SET GLOBAL query_cache_entry_max_rows=409600;
EOSQL

${MYSQL_CMD_WITH_PASS} < /dbt/scripts/init.sql

${MYSQL_CMD_WITH_PASS} <<-EOSQL
    SET builtin_storage_volume AS DEFAULT STORAGE VOLUME;
EOSQL

echo "StarRocks initialization completed!"