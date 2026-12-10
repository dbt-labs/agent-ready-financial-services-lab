with staging_count as (

    select count(*) as loan_count
    from {{ ref('stg_financial_services__loan') }}

),

fact_count as (

    select count(*) as loan_count
    from {{ ref('fct_loan_observations') }}

),

summary as (

    select
        grade_key,
        loan_count,
        measured_count,
        missing_amount_count,
        review_count
    from {{ ref('mart_loan_review_summary') }}

),

summary_count as (

    select coalesce(sum(loan_count), 0) as loan_count
    from summary

)

select
    'fact_row_count_matches_staging' as check_name,
    null as grade_key,
    fact_count.loan_count as observed_count,
    staging_count.loan_count as expected_count
from fact_count
cross join staging_count
where fact_count.loan_count <> staging_count.loan_count

union all

select
    'summary_loan_count_matches_fact' as check_name,
    null as grade_key,
    summary_count.loan_count as observed_count,
    fact_count.loan_count as expected_count
from summary_count
cross join fact_count
where summary_count.loan_count <> fact_count.loan_count

union all

select
    'measured_plus_missing_matches_total' as check_name,
    grade_key,
    measured_count + missing_amount_count as observed_count,
    loan_count as expected_count
from summary
where (measured_count + missing_amount_count) is distinct from loan_count

union all

select
    'review_count_does_not_exceed_measured_count' as check_name,
    grade_key,
    review_count as observed_count,
    measured_count as expected_count
from summary
where review_count > measured_count
