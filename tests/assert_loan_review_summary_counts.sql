select
    grade_key,
    loan_count,
    measured_count,
    missing_amount_count,
    review_count
from {{ ref('mart_loan_review_summary') }}
where loan_count is null
    or measured_count is null
    or missing_amount_count is null
    or review_count is null
    or loan_count <= 0
    or measured_count < 0
    or missing_amount_count < 0
    or review_count < 0
    or loan_count <> measured_count + missing_amount_count
    or review_count > measured_count
