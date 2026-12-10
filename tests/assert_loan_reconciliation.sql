with staging as (

    select count(*) as staging_count
    from {{ ref('stg_financial_services__loan') }}

),

fact as (

    select count(*) as fact_count
    from {{ ref('fct_loan_observations') }}

),

summary as (

    select grade_key, loan_count, measured_count, missing_amount_count, review_count
    from {{ ref('mart_loan_review_summary') }}

),

summary_total as (

    select coalesce(sum(loan_count), 0) as summary_count
    from summary

)

select
    'fact_rows_equal_staging_rows' as invariant,
    cast(null as varchar) as grade_key,
    fact_count as actual_count,
    staging_count as expected_count
from fact
cross join staging
where fact_count <> staging_count

union all

select
    'summary_loans_equal_fact_rows',
    cast(null as varchar),
    summary_count,
    fact_count
from summary_total
cross join fact
where summary_count <> fact_count

union all

select
    'measured_plus_missing_equals_loan_count',
    grade_key,
    measured_count + missing_amount_count,
    loan_count
from summary
where measured_count + missing_amount_count is distinct from loan_count

union all

select
    'review_count_does_not_exceed_measured_count',
    grade_key,
    review_count,
    measured_count
from summary
where review_count > measured_count
