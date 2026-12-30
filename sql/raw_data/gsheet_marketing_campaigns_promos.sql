CREATE TABLE IF NOT EXISTS raw_data.gsheet_marketing_campaigns_promos (
    campaign_promo_id   VARCHAR(65535),
    campaign_name       VARCHAR(65535),
    promo_code          VARCHAR(65535),
    discount_type       VARCHAR(65535),
    discount_value      VARCHAR(65535),
    min_order_subtotal  VARCHAR(65535),
    start_date          VARCHAR(65535),
    end_date            VARCHAR(65535),
    target_city         VARCHAR(65535),
    _ingest_date        VARCHAR(10),
    _extracted_at       VARCHAR(40),
    _run_id             VARCHAR(250),
    _loaded_at          TIMESTAMP DEFAULT GETDATE()
)
SORTKEY (_ingest_date)
