select
    case when purpose is null then 'missing:' else 'value:' || purpose end as purpose_key,
    coalesce(purpose, 'Unknown') as purpose,
    count(*) as loan_count,
    sum(loan_amount) as total_loan_amount,
    sum(funded_amount) as total_funded_amount,
    avg(interest_rate) as avg_interest_rate
from {{ ref('int_loans__normalized') }} as loans
group by loans.purpose
