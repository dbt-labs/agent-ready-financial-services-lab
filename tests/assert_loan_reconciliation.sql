with staging_counts as (

    select count(*) as row_count
    from {{ ref('stg_financial_services__loan') }}

),

fact_counts as (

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

summary_counts as (

    select coalesce(sum(loan_count), 0) as loan_count
    from summary

)

select
    'fact_vs_staging' as failed_check,
    cast(null as varchar) as grade_key,
    fact_counts.row_count as actual_count,
    staging_counts.row_count as expected_count
from fact_counts
cross join staging_counts
where fact_counts.row_count <> staging_counts.row_count

union all

select
    'summary_vs_fact',
    cast(null as varchar),
    summary_counts.loan_count,
    fact_counts.row_count
from summary_counts
cross join fact_counts
where summary_counts.loan_count <> fact_counts.row_count

union all

select
    'amount_counts_vs_loan_count',
    grade_key,
    measured_count + missing_amount_count,
    loan_count
from summary
where measured_count + missing_amount_count <> loan_count

union all

select
    'review_count_exceeds_measured_count',
    grade_key,
    review_count,
    measured_count
from summary
where review_count > measured_count
