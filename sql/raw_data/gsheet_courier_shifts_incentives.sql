CREATE TABLE IF NOT EXISTS raw_data.gsheet_courier_shifts_incentives (
    shift_id              VARCHAR(65535),
    courier_id            VARCHAR(65535),
    city                  VARCHAR(65535),
    vehicle_type          VARCHAR(65535),
    shift_start_ts        VARCHAR(65535),
    shift_end_ts          VARCHAR(65535),
    base_hourly_rate      VARCHAR(65535),
    peak_bonus_per_order  VARCHAR(65535),
    _ingest_date          VARCHAR(10),
    _extracted_at         VARCHAR(40),
    _run_id               VARCHAR(250),
    _loaded_at            TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
