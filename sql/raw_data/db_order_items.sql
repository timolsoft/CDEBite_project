CREATE TABLE IF NOT EXISTS raw_data.db_order_items (
    order_item_id     VARCHAR(65535),
    order_id          VARCHAR(65535),
    item_name         VARCHAR(65535),
    item_category     VARCHAR(65535),
    quantity          VARCHAR(65535),
    unit_price        VARCHAR(65535),
    line_total        VARCHAR(65535),
    created_at        VARCHAR(65535),
    _ingest_date      VARCHAR(10),
    _extracted_at     VARCHAR(40),
    _run_id           VARCHAR(250),
    _loaded_at        TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
