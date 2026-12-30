CREATE TABLE IF NOT EXISTS raw_data.db_couriers (
    courier_id        VARCHAR(65535),
    full_name         VARCHAR(65535),
    phone_number      VARCHAR(65535),
    city              VARCHAR(65535),
    vehicle_type      VARCHAR(65535),
    created_at        VARCHAR(65535),
    _ingest_date      VARCHAR(10),
    _extracted_at     VARCHAR(40),
    _run_id           VARCHAR(250),
    _loaded_at        TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
