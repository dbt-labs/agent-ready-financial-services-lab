with staging_counts as (

    select count(*) as staging_row_count
    from {{ ref('stg_financial_services__loan') }}

),

fact_counts as (

    select count(*) as fact_row_count
    from {{ ref('fct_loan_observations') }}

),

grade_counts as (

    select
        grade_key,
        loan_count,
        measured_count,
        missing_amount_count,
        review_count
    from {{ ref('mart_loan_review_summary') }}

),

summary_counts as (

    select coalesce(sum(loan_count), 0) as summary_loan_count
    from grade_counts

)

select
    'fact_row_count_vs_staging' as failed_check,
    cast(null as varchar) as grade_key,
    fact_counts.fact_row_count as observed_count,
    staging_counts.staging_row_count as reference_count
from fact_counts
cross join staging_counts
where fact_counts.fact_row_count <> staging_counts.staging_row_count

union all

select
    'summary_loan_count_vs_fact' as failed_check,
    cast(null as varchar) as grade_key,
    summary_counts.summary_loan_count as observed_count,
    fact_counts.fact_row_count as reference_count
from summary_counts
cross join fact_counts
where summary_counts.summary_loan_count <> fact_counts.fact_row_count

union all

select
    'measured_plus_missing_vs_loan_count' as failed_check,
    grade_key,
    measured_count + missing_amount_count as observed_count,
    loan_count as reference_count
from grade_counts
where (measured_count + missing_amount_count) is distinct from loan_count

union all

select
    'review_count_exceeds_measured_count' as failed_check,
    grade_key,
    review_count as observed_count,
    measured_count as reference_count
from grade_counts
where review_count > measured_count
