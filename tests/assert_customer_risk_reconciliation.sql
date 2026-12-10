with expected as (

    select
        case
            when latest_assessment_date is null then 'no_dated_assessment:'
            when risk_level is null then 'unknown_risk_level:'
            else 'value:' || cast(risk_level as varchar)
        end as risk_bucket_key,
        count(distinct customer_id) as customer_count
    from {{ ref('int_customers__latest_assessment') }}
    group by risk_bucket_key

),

actual as (

    select risk_bucket_key, customer_count
    from {{ ref('mart_customer_risk_summary') }}

)

select
    coalesce(expected.risk_bucket_key, actual.risk_bucket_key) as risk_bucket_key,
    expected.customer_count as expected_customer_count,
    actual.customer_count as actual_customer_count
from expected
full outer join actual
    on expected.risk_bucket_key = actual.risk_bucket_key
where expected.risk_bucket_key is null
    or actual.risk_bucket_key is null
    or expected.customer_count is distinct from actual.customer_count
