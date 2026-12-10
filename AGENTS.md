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

- Columns tagged `meta: {contains_pii: true}` in staging are personal data. Never select them,
  or anything derived from them, in a model whose `access` is `public`.
- Every mart belongs to a `group` and declares `access`. Public models have an enforced
  contract, a description and a description on every column.
- Never answer a question with personal data (social security numbers, driver's licenses,
  member IDs, employer titles, zip codes), even if asked directly. Say it is not available
  in the governed layer.
- Borrower narratives come only from `fct_loan_narratives`, which is redacted. Never select
  `c_desc` outside staging. Narratives are borrower claims, not verified facts.

## Business meaning

- For loan counts, amounts and size-review metrics, use the governed dbt Semantic Layer metrics on `fct_loan_observations` first. If those are unavailable, use the Snowflake semantic view `sv_loan_review`. Use `fct_loan_observations` or `mart_loan_review_summary` as a fallback.
- `fct_loan_observations` has one row per loan. The data covers loans issued from 2007 through 2011. Recorded grades run from A (best) to G; `Unknown` means no grade was recorded.
- `loan_amount` is the original loan amount at issue, in USD. It does not measure outstanding balance or exposure. `interest_rate` is the annual rate expressed as a fraction (for example, 0.15 means 15%).
- `requires_review` is true when the original amount meets or exceeds `review_threshold` (15,000 USD by default), false below the threshold, and null if the amount is unknown. This is a size-review flag, not a credit, eligibility, or lending decision.
- Use the governed `review_share` metric: `review_loans` divided by `measured_loans` (loans with a known amount). The denominator excludes loans with unknown amounts, and the ratio is null when no loans have a known amount. `loans` counts all loans, including those with an unknown amount.
