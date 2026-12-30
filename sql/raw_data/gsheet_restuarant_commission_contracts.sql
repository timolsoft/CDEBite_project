CREATE TABLE IF NOT EXISTS raw_data.gsheet_restuarant_commission_contracts (
    contract_id       VARCHAR(65535),
    restaurant_id     VARCHAR(65535),
    restaurant_name   VARCHAR(65535),
    commission_pct    VARCHAR(65535),
    onboarding_fee    VARCHAR(65535),
    effective_from    VARCHAR(65535),
    effective_to      VARCHAR(65535),
    _ingest_date      VARCHAR(10),
    _extracted_at     VARCHAR(40),
    _run_id           VARCHAR(250),
    _loaded_at        TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
