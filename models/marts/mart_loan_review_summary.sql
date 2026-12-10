with by_grade as (

    select
        grade_key,
        max(grade_name) as grade_name,
        count(*) as loans,
        count(loan_amount) as measured_loans,
        sum(case when loan_amount >= {{ var('review_threshold') }} then 1 else 0 end) as review_loans,
        sum(loan_amount) as total_loan_amount
    from {{ ref('int_loans__normalized') }}
    group by grade_key

)

select
    grade_key,
    grade_name,
    loans,
    measured_loans,
    review_loans,
    total_loan_amount,
    review_loans / nullif(measured_loans, 0) as review_share
from by_grade
