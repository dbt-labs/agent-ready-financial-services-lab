{{ config(materialized='table') }}

with grade_totals as (

    select
        grade_key,
        min(grade_name) as grade_name,
        count(*) as loan_count,
        count(loan_amount) as measured_loans,
        count(case when loan_amount is null then 1 end) as missing_amount_count,
        count(case when loan_amount >= {{ var('review_threshold') }} then 1 end) as review_loans,
        sum(loan_amount) as total_loan_amount,
        avg(loan_amount) as average_loan_amount,
        avg(interest_rate) as average_interest_rate
    from {{ ref('int_loans__normalized') }}
    group by grade_key

)

select
    grade_key,
    grade_name,
    loan_count,
    measured_loans,
    missing_amount_count,
    review_loans,
    total_loan_amount,
    average_loan_amount,
    average_interest_rate,
    cast(review_loans as float) / nullif(measured_loans, 0) as review_share
from grade_totals
