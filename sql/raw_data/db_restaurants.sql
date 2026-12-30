CREATE TABLE IF NOT EXISTS raw_data.db_restaurants (
    restaurant_id       VARCHAR(65535),
    restaurant_name     VARCHAR(65535),
    cuisine_type        VARCHAR(65535),
    city                VARCHAR(65535),
    street_address      VARCHAR(65535),
    latitude            VARCHAR(65535),
    longitude           VARCHAR(65535),
    avg_prep_time_mins  VARCHAR(65535),
    is_active           VARCHAR(65535),
    created_at          VARCHAR(65535),
    updated_at          VARCHAR(65535),
    _ingest_date        VARCHAR(10),
    _extracted_at       VARCHAR(40),
    _run_id             VARCHAR(250),
    _loaded_at          TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
