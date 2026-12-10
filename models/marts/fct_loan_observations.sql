with normalized_loans as (

    select
        loan_id,
        grade_key,
        grade_name,
        loan_status,
        purpose,
        term_months,
        issue_month,
        loan_amount,
        interest_rate
    from {{ ref('int_loans__normalized') }}

)

select
    loan_id,
    grade_key,
    grade_name,
    loan_status,
    purpose,
    term_months,
    issue_month,
    loan_amount as loan_amount_usd,
    interest_rate as interest_rate_fraction,
    loan_amount >= {{ var('review_threshold', 15000) }} as requires_review
from normalized_loans
