with loans_by_grade as (

    select
        grade_key,
        grade_name,
        count(*) as loans,
        count(loan_amount_usd) as measured_loans,
        count(case when requires_review then 1 end) as review_loans,
        sum(loan_amount_usd) as total_loan_amount,
        avg(loan_amount_usd) as average_loan_amount,
        avg(interest_rate_fraction) as average_interest_rate
    from {{ ref('fct_loan_observations') }}
    group by grade_key, grade_name

)

select
    grade_key,
    grade_name,
    loans,
    measured_loans,
    review_loans,
    review_loans / nullif(measured_loans, 0) as review_share,
    total_loan_amount,
    average_loan_amount,
    average_interest_rate,
    loans as loan_count
from loans_by_grade
