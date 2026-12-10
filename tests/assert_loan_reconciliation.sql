with staging_totals as (

    select count(*) as row_count
    from {{ ref('stg_financial_services__loan') }}

),

fact_totals as (

    select count(*) as row_count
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

summary_totals as (

    select coalesce(sum(loan_count), 0) as row_count
    from summary

)

select
    'fact_row_count_matches_staging' as check_name,
    cast(null as varchar) as grade_key,
    fact_totals.row_count as actual_count,
    staging_totals.row_count as reference_count
from fact_totals
cross join staging_totals
where fact_totals.row_count <> staging_totals.row_count

union all

select
    'summary_loan_count_matches_fact' as check_name,
    cast(null as varchar) as grade_key,
    summary_totals.row_count as actual_count,
    fact_totals.row_count as reference_count
from summary_totals
cross join fact_totals
where summary_totals.row_count <> fact_totals.row_count

union all

select
    'measured_and_missing_counts_match_loan_count' as check_name,
    grade_key,
    measured_count + missing_amount_count as actual_count,
    loan_count as reference_count
from summary
where measured_count + missing_amount_count is distinct from loan_count

union all

select
    'review_count_does_not_exceed_measured_count' as check_name,
    grade_key,
    review_count as actual_count,
    measured_count as reference_count
from summary
where review_count > measured_count
