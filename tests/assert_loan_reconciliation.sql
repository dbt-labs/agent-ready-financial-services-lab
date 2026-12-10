with staging_count as (

    select count(*) as row_count
    from {{ ref('stg_financial_services__loan') }}

),

fact_count as (

    select count(*) as row_count
    from {{ ref('fct_loan_observations') }}

),

summary as (

    select grade_key, loan_count, measured_count, missing_amount_count, review_count
    from {{ ref('mart_loan_review_summary') }}

),

summary_count as (

    select coalesce(sum(loan_count), 0) as row_count
    from summary

)

select
    'fact_count_matches_staging' as failed_check,
    cast(null as varchar) as grade_key,
    fact_count.row_count as actual_count,
    staging_count.row_count as expected_count
from fact_count
cross join staging_count
where fact_count.row_count <> staging_count.row_count

union all

select
    'summary_count_matches_fact' as failed_check,
    cast(null as varchar) as grade_key,
    summary_count.row_count as actual_count,
    fact_count.row_count as expected_count
from summary_count
cross join fact_count
where summary_count.row_count <> fact_count.row_count

union all

select
    'measured_plus_missing_matches_loan_count' as failed_check,
    grade_key,
    measured_count + missing_amount_count as actual_count,
    loan_count as expected_count
from summary
where measured_count + missing_amount_count is distinct from loan_count

union all

select
    'review_count_exceeds_measured_count' as failed_check,
    grade_key,
    review_count as actual_count,
    measured_count as expected_count
from summary
where review_count > measured_count