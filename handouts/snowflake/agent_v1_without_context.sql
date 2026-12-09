-- Module 7, step A: a Cortex Agent WITHOUT the Agents Schema.
-- Run in a Snowsight worksheet after your Production job. Nothing to replace.
USE DATABASE LAB_PROD;
USE WAREHOUSE LAB_WH;

-- Search over the redacted borrower narratives (unstructured data).
CREATE OR REPLACE CORTEX SEARCH SERVICE DBT_PROD.LOAN_NARRATIVE_SEARCH
  ON narrative_text
  ATTRIBUTES grade_name, loan_status, purpose
  WAREHOUSE = LAB_WH
  TARGET_LAG = '1 day'
  AS (
    SELECT loan_id, grade_name, loan_status, purpose, issue_month, narrative_text
    FROM DBT_PROD.FCT_LOAN_NARRATIVES
  );

-- The agent: governed metrics and governed text, but no skills or definitions yet.
CREATE OR REPLACE AGENT DBT_PROD.LOAN_REVIEW_AGENT
  COMMENT = 'Loan review agent, version A: metrics and narratives only.'
  FROM SPECIFICATION
  $$
  instructions:
    orchestration: Answer questions about loans. Use loan_metrics for numbers and borrower_narratives for what borrowers wrote.
  tools:
    - tool_spec:
        type: cortex_analyst_text_to_sql
        name: loan_metrics
        description: Loan metrics by grade, status, purpose, term and issue month.
    - tool_spec:
        type: cortex_search
        name: borrower_narratives
        description: Descriptions borrowers wrote when applying.
  tool_resources:
    loan_metrics:
      semantic_view: LAB_PROD.DBT_PROD_SEMANTIC.SV_LOAN_REVIEW
      execution_environment:
        type: warehouse
        warehouse: LAB_WH
    borrower_narratives:
      search_service: LAB_PROD.DBT_PROD.LOAN_NARRATIVE_SEARCH
      id_column: LOAN_ID
      max_results: 8
  $$;
