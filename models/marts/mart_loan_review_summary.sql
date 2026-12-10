with grade_counts as (

    select
        grade_key,
        min(grade_name) as grade_name,
        count(*) as loan_count,
        count(loan_amount) as measured_count,
        count(*) - count(loan_amount) as missing_amount_count,
        count(case when loan_amount >= {{ var('review_threshold') }} then 1 end) as review_count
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
    cast(review_count as double) / nullif(measured_count, 0) as review_share
from grade_counts
