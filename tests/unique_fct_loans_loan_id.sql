select
    loan_id,
    count(*) as loan_count
from {{ ref('fct_loans') }}
where loan_id is not null
group by loan_id
having count(*) > 1
