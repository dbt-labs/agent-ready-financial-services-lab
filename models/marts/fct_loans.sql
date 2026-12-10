{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='loan_id'
) }}

select
    loans.loan_id,
    loans.grade_key,
    loans.grade_name,
    loans.sub_grade,
    loans.loan_status,
    loans.purpose,
    loans.home_ownership,
    loans.addr_state,
    loans.term_months,
    loans.issue_month,
    loans.loan_amount,
    loans.funded_amount,
    loans.interest_rate,
    loans.annual_income,
    loans.debt_to_income,
    loans.synced_at
from {{ ref('int_loans__normalized') }} as loans

{% if is_incremental() %}
-- synced_at is a load timestamp, not a guaranteed change watermark.
left join {{ this }} as existing
    on loans.loan_id = existing.loan_id
where existing.loan_id is null
    or loans.grade_key is distinct from existing.grade_key
    or loans.grade_name is distinct from existing.grade_name
    or loans.sub_grade is distinct from existing.sub_grade
    or loans.loan_status is distinct from existing.loan_status
    or loans.purpose is distinct from existing.purpose
    or loans.home_ownership is distinct from existing.home_ownership
    or loans.addr_state is distinct from existing.addr_state
    or loans.term_months is distinct from existing.term_months
    or loans.issue_month is distinct from existing.issue_month
    or loans.loan_amount is distinct from existing.loan_amount
    or loans.funded_amount is distinct from existing.funded_amount
    or loans.interest_rate is distinct from existing.interest_rate
    or loans.annual_income is distinct from existing.annual_income
    or loans.debt_to_income is distinct from existing.debt_to_income
    or loans.synced_at is distinct from existing.synced_at
{% endif %}
