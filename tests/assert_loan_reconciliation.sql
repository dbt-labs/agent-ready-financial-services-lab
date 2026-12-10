with grade_summary as (

    select
        grade_key,
        loan_count,
        measured_count,
        missing_amount_count,
        review_count
    from {{ ref('mart_loan_review_summary') }}

),

fact_total as (

    select count(*) as row_count
    from {{ ref('fct_loan_observations') }}

),

staging_total as (

    select count(*) as row_count
    from {{ ref('stg_financial_services__loan') }}

),

summary_total as (

    select coalesce(sum(loan_count), 0) as row_count
    from grade_summary

)

select
    'fact_count_must_equal_staging_count' as assertion,
    null as grade_key,
    fact_total.row_count as actual_count,
    staging_total.row_count as comparison_count
from fact_total
cross join staging_total
where fact_total.row_count <> staging_total.row_count

union all

select
    'summary_count_must_equal_fact_count' as assertion,
    null as grade_key,
    summary_total.row_count as actual_count,
    fact_total.row_count as comparison_count
from summary_total
cross join fact_total
where summary_total.row_count <> fact_total.row_count

union all

select
    'measured_plus_missing_must_equal_loan_count' as assertion,
    grade_key,
    measured_count + missing_amount_count as actual_count,
    loan_count as comparison_count
from grade_summary
where measured_count + missing_amount_count is distinct from loan_count

union all

select
    'review_count_must_not_exceed_measured_count' as assertion,
    grade_key,
    review_count as actual_count,
    measured_count as comparison_count
from grade_summary
where review_count > measured_count
