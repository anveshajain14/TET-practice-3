# Sarathi Logistics — TET Practice 3

- **Candidate name:** Anvesha Jain
- **Candidate ID:** CE/2026/07/1361
- **Catalog used:** `sarathi`
- **Repository root:** `sarathi_logistics/`

## Models used

- `system.ai.qwen35-122b-a10b` — driver-note classification in T7 through `ai_query` and contract QA and credit-claim agent LLM in T8 and T9.
- `databricks-gte-large-en` — contract-chunk embeddings in T8.
- `sarathi.ai.credit_claim_agent` — MLflow model deployed for the T9 credit-claim endpoint.

## Task deliverables

All paths below are relative to `TET-practice-3/sarathi_logistics/`.


T1 — Landing and raw ingestion : `src/T1 Landing and raw ingestion`; raw ingestion results are in the `sarathi.bronze` schema. 

 T2 — Trusted shipments and tracking events : `src/T2 Trusted shipments and tracking events`; trusted/gold results are in the `sarathi.silver` and `sarathi.gold` schemas. 

 T3 — Driver history : `src/T3 Driver History`; executed queries and outputs are in the notebook.

 T4 — Freight, delivery performance and billing : `src/T4 Freight, delivery performance and billing`; billing results are in the `sarathi.silver` and `sarathi.gold` schemas. 

 T5 — Delivery audit : `src/T5 Audit`; audit results are in `sarathi.gold.job_delivery_audit`.

 T6 — Delivery performance queries and dashboard : `src/T6 queries`; `src/dashboards/sarathi_delivery_performance.lvdash.json`; deployment definition in `resources/sarathi_dashboard.dashboard.yml`. 

 T7 — Driver-note exception extraction : `src/T7`; output `sarathi.silver.driver_note_exceptions`; evaluation in the `sarathi-t7-exception-quality` MLflow experiment. 

 T8 — Contract QA and terms : `src/T8`; chunks `sarathi.ai.contract_chunks`; AI Search index `sarathi.ai.contract_chunks_index`; QA results `sarathi.gold.contract_qa_eval_results`; terms `sarathi.gold.contract_terms` and `sarathi.gold.contract_terms_corrections`; evaluation in the `sarathi-t8-contract-qa` MLflow experiment. 

 T9 — Credit-claim agent : `src/T9`; agent implementation `src/credit_claim_agent.py`; decisions `sarathi.gold.credit_claim_decisions`; reference decisions `sarathi.gold.credit_claim_reference_decisions`. Repository exports are in `T9 deliverables/`: function definitions, decision/reference CSVs, evaluation summary, DC01/DC02 traces, and the sample endpoint request/response. 

## Bundle execution

Job and pipeline orchestration is defined in `databricks.yml` and `resources/`; use the deployed Declarative Automation Bundle resources for scheduled execution.