with fact_totals as (

    select count(*) as fact_rows
    from {{ ref('fct_loan_observations') }}

),

staging_totals as (

    select count(*) as staging_rows
    from {{ ref('stg_financial_services__loan') }}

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

    select coalesce(sum(loan_count), 0) as summary_rows
    from grade_summary

)

select
    'fact_rows_match_staging' as failed_check,
    cast(null as varchar) as grade_key,
    fact_rows as observed_count,
    staging_rows as expected_count
from fact_totals
cross join staging_totals
where fact_rows <> staging_rows

union all

select
    'summary_rows_match_fact',
    cast(null as varchar),
    summary_rows,
    fact_rows
from summary_totals
cross join fact_totals
where summary_rows <> fact_rows

union all

select
    'measured_plus_missing_matches_loan_count',
    grade_key,
    measured_count + missing_amount_count,
    loan_count
from grade_summary
where measured_count + missing_amount_count is distinct from loan_count

union all

select
    'review_count_does_not_exceed_measured_count',
    grade_key,
    review_count,
    measured_count
from grade_summary
where review_count > measured_count
