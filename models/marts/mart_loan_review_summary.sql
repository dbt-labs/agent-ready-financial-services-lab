with grade_totals as (

    select
        grade_key,
        max(grade_name) as grade_name,
        count(*) as loan_count,
        count(loan_amount) as measured_loans,
        count(case when requires_review then 1 end) as review_loans,
        sum(loan_amount) as total_loan_amount,
        avg(loan_amount) as average_loan_amount,
        avg(interest_rate) as average_interest_rate
    from {{ ref('fct_loan_observations') }}
    group by grade_key

)

select
    grade_key,
    grade_name,
    loan_count,
    measured_loans,
    review_loans,
    total_loan_amount,
    average_loan_amount,
    average_interest_rate,
    review_loans / nullif(measured_loans, 0) as review_share
from grade_totals
