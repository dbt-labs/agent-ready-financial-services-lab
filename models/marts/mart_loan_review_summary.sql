{{ config(materialized='table') }}

with by_grade as (

    select
        grade_key,
        max(grade_name) as grade_name,
        cast(count(*) as number(38, 0)) as loan_count,
        cast(count(loan_amount) as number(38, 0)) as measured_count,
        cast(count(*) - count(loan_amount) as number(38, 0)) as missing_amount_count,
        cast(
            sum(case when loan_amount >= {{ var('review_threshold') }} then 1 else 0 end)
            as number(38, 0)
        ) as review_count,
        sum(loan_amount) as total_loan_amount,
        avg(loan_amount) as mean_loan_amount
    from {{ ref('int_loans__normalized') }}
    group by grade_key

)

select
    grade_key,
    grade_name,
    loan_count,
    measured_count,
    missing_amount_count,
    review_count,
    total_loan_amount,
    mean_loan_amount,
    review_count / nullif(measured_count, 0) as review_share
from by_grade