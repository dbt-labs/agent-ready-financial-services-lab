with fact_counts as (

    select
        grade_key,
        count(*) as loan_count
    from {{ ref('fct_loans') }}
    group by grade_key

),

summary_counts as (

    select
        grade_key,
        loan_count
    from {{ ref('mart_loans_by_grade') }}

)

select
    coalesce(fact_counts.grade_key, summary_counts.grade_key) as grade_key,
    fact_counts.loan_count as fact_loan_count,
    summary_counts.loan_count as summary_loan_count
from fact_counts
full outer join summary_counts
    on fact_counts.grade_key = summary_counts.grade_key
where fact_counts.grade_key is null
    or summary_counts.grade_key is null
    or fact_counts.loan_count is distinct from summary_counts.loan_count
