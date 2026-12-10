select
    grade_key,
    max(grade_name) as grade_name,
    count(*) as loan_count,
    sum(loan_amount) as total_loan_amount,
    sum(funded_amount) as total_funded_amount,
    avg(interest_rate) as average_interest_rate
from {{ ref('int_loans__normalized') }}
group by grade_key
