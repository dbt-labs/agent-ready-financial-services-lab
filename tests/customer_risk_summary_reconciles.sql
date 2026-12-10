with upstream_totals as (

    select
        count(*) as customer_count,
        count(latest_assessment_date) as assessed_customer_count
    from {{ ref('int_customers__latest_assessment') }}

),

mart_totals as (

    select
        coalesce(sum(customer_count), 0) as customer_count,
        coalesce(sum(assessed_customer_count), 0) as assessed_customer_count
    from {{ ref('mart_customer_risk_summary') }}

)

select
    upstream_totals.customer_count as expected_customer_count,
    mart_totals.customer_count as actual_customer_count,
    upstream_totals.assessed_customer_count as expected_assessed_customer_count,
    mart_totals.assessed_customer_count as actual_assessed_customer_count
from upstream_totals
cross join mart_totals
where upstream_totals.customer_count <> mart_totals.customer_count
    or upstream_totals.assessed_customer_count <> mart_totals.assessed_customer_count
