CREATE OR REPLACE FUNCTION sarathi.ai.shipment_facts(p_shipment_id string collate UTF8_BINARY)
RETURNS TABLE (shipment_id string collate UTF8_BINARY, customer_id string collate UTF8_BINARY, contract_ref string collate UTF8_BINARY, current_status string collate UTF8_BINARY, promised_by timestamp, delivery_time timestamp, delay_hours double, freight_inr decimal(14,2), failed_attempts int)
RETURN SELECT s.shipment_id, s.customer_id, c.contract_id AS contract_ref, s.current_status,
       s.promised_by, s.delivery_time,
       (unix_timestamp(s.delivery_time) - unix_timestamp(s.promised_by)) / 3600.0 AS delay_hours,
       CAST(s.freight_inr AS DECIMAL(14,2)) AS freight_inr,
       CAST(s.failed_attempts AS INT) AS failed_attempts
FROM sarathi.gold.fact_shipments s
LEFT JOIN sarathi.gold.dim_customers c ON c.customer_id = s.customer_id
WHERE s.shipment_id = p_shipment_id;

CREATE OR REPLACE FUNCTION sarathi.ai.shipment_exception_codes(p_shipment_id string collate UTF8_BINARY)
RETURNS TABLE (note_id string collate UTF8_BINARY, event_id string collate UTF8_BINARY, exception_code string collate UTF8_BINARY)
RETURN SELECT n.note_id, n.event_id, n.exception_code
FROM sarathi.silver.driver_note_exceptions n
JOIN sarathi.gold.fact_tracking_events e ON e.event_id = n.event_id
WHERE n.shipment_id = p_shipment_id
  AND e.event_type = 'DELIVERY_FAILED'
  AND n.exception_code IS NOT NULL;

CREATE OR REPLACE FUNCTION sarathi.ai.customer_contract_terms(p_customer_id string collate UTF8_BINARY)
RETURNS TABLE (contract_ref string collate UTF8_BINARY, grace_period_hours int, credit_pct_per_hour double, credit_cap_pct double, excluded_reasons array<string collate UTF8_BINARY>, claim_window_days int)
RETURN SELECT t.contract_ref,
       CAST(t.grace_period_hours AS INT) AS grace_period_hours,
       CAST(t.credit_pct_per_hour AS DOUBLE) AS credit_pct_per_hour,
       CAST(t.credit_cap_pct AS DOUBLE) AS credit_cap_pct,
       t.excluded_reasons,
       CAST(t.claim_window_days AS INT) AS claim_window_days
FROM sarathi.gold.contract_terms t
JOIN sarathi.gold.dim_customers c ON c.contract_id = t.contract_ref
WHERE c.customer_id = p_customer_id;

CREATE OR REPLACE FUNCTION sarathi.ai.credit_amount(p_delay_hours double, p_grace_period_hours double, p_credit_pct_per_hour double, p_credit_cap_pct double, p_freight_inr double)
RETURNS DOUBLE
RETURN ROUND(
    LEAST(
        GREATEST(CAST(FLOOR(p_delay_hours) AS DOUBLE) - p_grace_period_hours, 0)
            * (p_credit_pct_per_hour / 100.0) * p_freight_inr,
        (p_credit_cap_pct / 100.0) * p_freight_inr),
    2);
