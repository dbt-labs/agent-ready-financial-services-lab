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
    case
        when loan_amount is null then null
        else loan_amount >= {{ var('review_threshold') }}
    end as requires_review
from {{ ref('int_loans__normalized') }}
