select
    loan_id,
    grade_key,
    grade_name,
    sub_grade,
    loan_status,
    purpose,
    home_ownership,
    addr_state,
    term_months,
    issue_month,
    loan_amount,
    funded_amount,
    interest_rate,
    annual_income,
    debt_to_income,
    loan_amount >= {{ var('review_threshold') }} as requires_review,
    synced_at
from {{ ref('int_loans__normalized') }}
