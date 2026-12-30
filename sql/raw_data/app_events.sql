CREATE TABLE IF NOT EXISTS raw_data.app_events (
    event_id          VARCHAR(65535),
    session_id        VARCHAR(65535),
    user_id           VARCHAR(65535),
    order_id          VARCHAR(65535),
    restaurant_id     VARCHAR(65535),
    event_name        VARCHAR(65535),
    event_timestamp   VARCHAR(65535),
    ingested_at       VARCHAR(65535),
    promo_code        VARCHAR(65535),
    device_platform   VARCHAR(65535),
    app_version       VARCHAR(65535),
    city              VARCHAR(65535),
    event_properties  VARCHAR(65535),
    _ingest_date      VARCHAR(10),
    _extracted_at     VARCHAR(40),
    _run_id           VARCHAR(250),
    _loaded_at        TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
