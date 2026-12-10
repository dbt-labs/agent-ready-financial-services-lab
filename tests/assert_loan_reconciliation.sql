with staging_total as (

    select count(*) as row_count
    from {{ ref('stg_financial_services__loan') }}

),

fact_total as (

    select count(*) as row_count
    from {{ ref('fct_loan_observations') }}

),

grade_totals as (

    select
        grade_key,
        loan_count,
        measured_count,
        missing_amount_count,
        review_count
    from {{ ref('mart_loan_review_summary') }}

),

summary_total as (

    select coalesce(sum(loan_count), 0) as row_count
    from grade_totals

)

select
    'facts_match_staging' as failed_check,
    cast(null as varchar) as grade_key,
    fact_total.row_count as actual_count,
    staging_total.row_count as expected_count
from fact_total
cross join staging_total
where fact_total.row_count <> staging_total.row_count

union all

select
    'summary_matches_facts' as failed_check,
    cast(null as varchar) as grade_key,
    summary_total.row_count as actual_count,
    fact_total.row_count as expected_count
from summary_total
cross join fact_total
where summary_total.row_count <> fact_total.row_count

union all

select
    'amount_counts_match_loan_count' as failed_check,
    grade_key,
    measured_count + missing_amount_count as actual_count,
    loan_count as expected_count
from grade_totals
where measured_count + missing_amount_count <> loan_count

union all

select
    'review_count_does_not_exceed_measured_count' as failed_check,
    grade_key,
    review_count as actual_count,
    measured_count as expected_count
from grade_totals
where review_count > measured_count
