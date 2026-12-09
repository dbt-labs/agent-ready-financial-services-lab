---
description: Use when answering questions about loan counts, loan amounts, size-review flags or review share.
uses:
  models:
    - fct_loan_observations
    - mart_loan_review_summary
    - sv_loan_review
---

# Loan amount review

- Answer numbers from the governed metrics in the `sv_loan_review` semantic view and the dbt Semantic Layer metrics, or from
  `fct_loan_observations` and `mart_loan_review_summary`. Read them with `ref()` in `dbt show`, or query the metrics with `dbt sl query`.
- `loan_amount` is the original amount at issue, in USD. It is not an outstanding balance or an
  exposure. Say so when someone asks about exposure or balance.
- A loan requires a size review when its amount is at or above 15,000 USD (the `review_threshold`
  project variable). It is a size review only, never a credit, eligibility or lending decision.
- Review share divides review loans by loans with a known amount (`measured_loans`), never by all
  loans. Use the governed `review_share` metric or column; do not recompute it.
- Loans were issued between 2007 and 2011. Grades run from A (best) to G.
