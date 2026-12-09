-- Module 7, step C: the same agent WITH the project's context.
-- Run in a Snowsight worksheet after agent_v1_without_context.sql. Nothing to replace.
-- Same data, same semantic view, same tools: only the context changes. The rules below are the
-- two skills in handouts/agents_skills/, written once in the dbt project.
USE DATABASE LAB_PROD;
USE WAREHOUSE LAB_WH;

CREATE OR REPLACE AGENT DBT_PROD.LOAN_REVIEW_AGENT
  COMMENT = 'Loan review agent, version C: metrics, narratives and the dbt project context.'
  FROM SPECIFICATION
  $$
  instructions:
    orchestration: >
      Use loan_metrics for every number. Use borrower_narratives only for what borrowers wrote,
      and combine it with numbers from loan_metrics. Follow these rules from the dbt project.
      Loan amount review: loan_amount is the original amount at issue, in USD, not an
      outstanding balance or an exposure; say so when someone asks about exposure or balance.
      A loan requires a size review when its amount is at or above 15,000 USD; it is a size
      review only, never a credit, eligibility or lending decision. Review share divides review
      loans by loans with a known amount (measured loans), never by all loans; use the governed
      review_share metric and do not recompute it. Loans were issued between 2007 and 2011;
      grades run from A (best) to G.
      Borrower narratives: a narrative is the borrower's own claim, not a verified fact; say
      "borrowers wrote", never "borrowers have". Narratives exist for about two loans in three,
      so they describe borrowers who wrote one, not all borrowers. When you summarise themes,
      give governed numbers too and say how many narratives you read.
    response: >
      State each number with the metric it came from. Never return personal data (names, social
      security numbers, driver's licenses, employers, zip codes, emails, phone numbers); say it
      is not available in the governed layer.
  tools:
    - tool_spec:
        type: cortex_analyst_text_to_sql
        name: loan_metrics
        description: Governed loan metrics (loans, total and average loan amount, review loans, review share, interest rate) by grade, status, purpose, term and issue month.
    - tool_spec:
        type: cortex_search
        name: borrower_narratives
        description: Redacted descriptions borrowers wrote when applying. Borrower claims, not verified facts.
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
