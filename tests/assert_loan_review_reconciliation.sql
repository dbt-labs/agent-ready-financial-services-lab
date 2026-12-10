with staging_count as (

    select count(*) as row_count
    from {{ ref('stg_financial_services__loan') }}

),

fact_count as (

    select count(*) as row_count
    from {{ ref('fct_loan_observations') }}

),

summary_by_grade as (

    select
        grade_key,
        loan_count,
        measured_loans,
        missing_amount_count,
        review_loans
    from {{ ref('mart_loan_review_summary') }}

),

summary_count as (

    select coalesce(sum(loan_count), 0) as row_count
    from summary_by_grade

)

select
    'fact_rows_match_staging' as check_name,
    cast(null as varchar) as grade_key,
    staging_count.row_count as expected_count,
    fact_count.row_count as actual_count
from staging_count
cross join fact_count
where fact_count.row_count <> staging_count.row_count

union all

select
    'summary_loans_match_fact' as check_name,
    cast(null as varchar) as grade_key,
    fact_count.row_count as expected_count,
    summary_count.row_count as actual_count
from fact_count
cross join summary_count
where summary_count.row_count <> fact_count.row_count

union all

select
    'measured_plus_missing_match_total' as check_name,
    grade_key,
    loan_count as expected_count,
    measured_loans + missing_amount_count as actual_count
from summary_by_grade
where measured_loans + missing_amount_count is distinct from loan_count

union all

select
    'review_loans_do_not_exceed_measured' as check_name,
    grade_key,
    measured_loans as expected_count,
    review_loans as actual_count
from summary_by_grade
where review_loans > measured_loans
