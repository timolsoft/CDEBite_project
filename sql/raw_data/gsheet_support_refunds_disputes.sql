CREATE TABLE IF NOT EXISTS raw_data.gsheet_support_refunds_disputes (
    ticket_id         VARCHAR(65535),
    order_id          VARCHAR(65535),
    reason            VARCHAR(65535),
    refund_amount     VARCHAR(65535),
    status            VARCHAR(65535),
    created_at        VARCHAR(65535),
    _ingest_date      VARCHAR(10),
    _extracted_at     VARCHAR(40),
    _run_id           VARCHAR(250),
    _loaded_at        TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
