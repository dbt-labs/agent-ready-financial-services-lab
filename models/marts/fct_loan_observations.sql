{{ config(materialized='table') }}

select
    loan_id,
    grade_key,
    grade_name,
    loan_status,
    purpose,
    term_months,
    issue_month,
    loan_amount,
    interest_rate,
    synced_at,
    loan_amount >= {{ var('review_threshold') }} as requires_review
from {{ ref('int_loans__normalized') }}
