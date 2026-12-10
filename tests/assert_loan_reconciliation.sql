with staging_totals as (

    select count(*) as staging_count
    from {{ ref('stg_financial_services__loan') }}

),

fact_totals as (

    select count(*) as fact_count
    from {{ ref('fct_loan_observations') }}

),

grade_summary as (

    select
        grade_key,
        loan_count,
        measured_count,
        missing_amount_count,
        review_count
    from {{ ref('mart_loan_review_summary') }}

),

summary_totals as (

    select coalesce(sum(loan_count), 0) as summary_count
    from grade_summary

)

select
    'fact_count_matches_staging' as failed_check,
    cast(null as varchar) as grade_key,
    fact_count as actual_count,
    staging_count as expected_count
from fact_totals
cross join staging_totals
where fact_count <> staging_count

union all

select
    'summary_count_matches_fact' as failed_check,
    cast(null as varchar) as grade_key,
    summary_count as actual_count,
    fact_count as expected_count
from summary_totals
cross join fact_totals
where summary_count <> fact_count

union all

select
    'measured_plus_missing_matches_loan_count' as failed_check,
    grade_key,
    measured_count + missing_amount_count as actual_count,
    loan_count as expected_count
from grade_summary
where measured_count + missing_amount_count <> loan_count

union all

select
    'review_count_does_not_exceed_measured_count' as failed_check,
    grade_key,
    review_count as actual_count,
    measured_count as expected_count
from grade_summary
where review_count > measured_count
