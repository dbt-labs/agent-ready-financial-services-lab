select
    loan_id,
    grade_key,
    grade_name,
    sub_grade,
    loan_status,
    purpose,
    term_months,
    issue_month,
    loan_amount as loan_amount_usd,
    interest_rate as interest_rate_fraction,
    loan_amount >= {{ var('review_threshold') }} as requires_review
from {{ ref('int_loans__normalized') }}
