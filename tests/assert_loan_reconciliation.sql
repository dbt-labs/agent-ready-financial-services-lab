with fact_by_grade as (

    select
        grade_key,
        count(*) as loans,
        count(loan_amount_usd) as measured_loans,
        count(case when requires_review then 1 end) as review_loans
    from {{ ref('fct_loan_observations') }}
    group by grade_key

),

summary as (

    select grade_key, loans, measured_loans, review_loans, review_share
    from {{ ref('mart_loan_review_summary') }}

),

comparison as (

    select
        coalesce(fact_by_grade.grade_key, summary.grade_key) as grade_key,
        fact_by_grade.grade_key is null or summary.grade_key is null as grade_missing,
        fact_by_grade.loans as fact_loans,
        summary.loans as summary_loans,
        fact_by_grade.measured_loans as fact_measured_loans,
        summary.measured_loans as summary_measured_loans,
        fact_by_grade.review_loans as fact_review_loans,
        summary.review_loans as summary_review_loans,
        fact_by_grade.review_loans / nullif(fact_by_grade.measured_loans, 0) as fact_review_share,
        summary.review_share as summary_review_share
    from fact_by_grade
    full outer join summary
        on fact_by_grade.grade_key = summary.grade_key

)

select *
from comparison
where grade_missing
    or fact_loans is distinct from summary_loans
    or fact_measured_loans is distinct from summary_measured_loans
    or fact_review_loans is distinct from summary_review_loans
    or fact_review_share is distinct from summary_review_share
