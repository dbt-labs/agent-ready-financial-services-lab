with fact_by_grade as (

    select
        grade_key,
        count(*) as loan_count,
        count(loan_amount) as measured_loans,
        count(case when requires_review then 1 end) as review_loans,
        sum(loan_amount) as total_loan_amount
    from {{ ref('fct_loan_observations') }}
    group by grade_key

),

summary_by_grade as (

    select
        grade_key,
        loan_count,
        measured_loans,
        review_loans,
        total_loan_amount
    from {{ ref('mart_loan_review_summary') }}

)

select
    coalesce(fact.grade_key, summary.grade_key) as grade_key,
    fact.loan_count as fact_loan_count,
    summary.loan_count as summary_loan_count,
    fact.measured_loans as fact_measured_loans,
    summary.measured_loans as summary_measured_loans,
    fact.review_loans as fact_review_loans,
    summary.review_loans as summary_review_loans,
    fact.total_loan_amount as fact_total_loan_amount,
    summary.total_loan_amount as summary_total_loan_amount
from fact_by_grade as fact
full outer join summary_by_grade as summary
    on fact.grade_key = summary.grade_key
where fact.grade_key is null
    or summary.grade_key is null
    or fact.loan_count is distinct from summary.loan_count
    or fact.measured_loans is distinct from summary.measured_loans
    or fact.review_loans is distinct from summary.review_loans
    or (fact.total_loan_amount is null) <> (summary.total_loan_amount is null)
    -- Amounts are floating point upstream; ignore differences smaller than half a cent.
    or abs(fact.total_loan_amount - summary.total_loan_amount) >= 0.005
