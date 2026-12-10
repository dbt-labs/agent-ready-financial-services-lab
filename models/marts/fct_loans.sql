select
    loan_id,
    grade_key,
    grade_name,
    sub_grade,
    loan_status,
    purpose,
    term_months,
    issue_month,
    loan_amount,
    funded_amount,
    interest_rate
from {{ ref('int_loans__normalized') }}
