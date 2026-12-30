CREATE TABLE IF NOT EXISTS raw_data.db_payments (
    payment_id        VARCHAR(65535),
    order_id          VARCHAR(65535),
    payment_method    VARCHAR(65535),
    payment_status    VARCHAR(65535),
    amount            VARCHAR(65535),
    currency          VARCHAR(65535),
    provider_txn_ref  VARCHAR(65535),
    attempt_number    VARCHAR(65535),
    created_at        VARCHAR(65535),
    updated_at        VARCHAR(65535),
    _ingest_date      VARCHAR(10),
    _extracted_at     VARCHAR(40),
    _run_id           VARCHAR(250),
    _loaded_at        TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
