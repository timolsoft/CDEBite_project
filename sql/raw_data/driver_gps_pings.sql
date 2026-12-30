CREATE TABLE IF NOT EXISTS raw_data.driver_gps_pings (
    ping_id           VARCHAR(65535),
    courier_id        VARCHAR(65535),
    order_id          VARCHAR(65535),
    ping_timestamp    VARCHAR(65535),
    received_at       VARCHAR(65535),
    latitude          VARCHAR(65535),
    longitude         VARCHAR(65535),
    speed_kmh         VARCHAR(65535),
    heading_deg       VARCHAR(65535),
    accuracy_m        VARCHAR(65535),
    courier_status    VARCHAR(65535),
    battery_pct       VARCHAR(65535),
    _ingest_date      VARCHAR(10),
    _extracted_at     VARCHAR(40),
    _run_id           VARCHAR(250),
    _loaded_at        TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
