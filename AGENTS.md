# Project rules for agents

These rules apply to dbt Wizard and to any other agent working in this repository.

## Engine

- Every model runs on **Snowflake**. Write Snowflake SQL. Do not change the staging
  configuration in `dbt_project.yml`.
- The raw data is the `loan` seed (`seeds/loan.csv`), standing in for a raw table landed from the lending system.
  Staging reads it with `ref('loan')`; intermediate reads staging; marts read intermediate with
  `ref()` (only `fct_loan_narratives` reads `c_desc` from staging). Never read the seed from a mart.
- Numeric source columns can arrive as text. Convert with `try_to_double(...)` or
  `try_to_number(...)` before arithmetic or comparisons; use `try_to_date(..., 'MON-YY')` for
  `issue_d`.
- Model contracts on Snowflake check column names and data types.

## Conventions

- This project runs on dbt v2. Nest generic test parameters under `arguments:`.
- Use `cast(... as type)`, never `::`.
- Read the review threshold with `var('review_threshold')`.
- Use `ref()`; never hard-code database or schema names.
- Never request, print or write credentials or tokens. Do not commit, push or change settings
  unless the person asks.

## Governance

- Treat staging columns tagged `contains_pii: true` and their derivatives as personal data. Keep them out of public models unless a specific declassification has been approved.
- Every mart belongs to a group and declares access. Public models have an enforced contract, a model description and a description on every column.
- Never answer a question with personal data, including social security numbers, driver's licenses, member IDs, employer titles or zip codes. Say it is not available in the governed layer.
- Use only `fct_loan_narratives` for borrower narratives, subject to its access rules. Only its redaction step may read `c_desc` from staging; never expose the original text. Narratives are borrower claims, not verified facts.


## Business meaning

- `loan_amount` (`loan_amnt` in staging) is the **original loan amount** at issue. It is not an outstanding balance.
- The review flag (`loan_amount >= review_threshold`) marks loans for a size review only. It is
  not a credit-risk, eligibility or lending decision.
- Missing amounts stay missing: never turn null into zero or false.
