with bucketed_customers as (

    select
        case
            when latest_assessment_date is null then 'no_dated_assessment:'
            when risk_level is null then 'unknown_risk_level:'
            else 'value:' || cast(risk_level as varchar)
        end as risk_bucket_key,
        case
            when latest_assessment_date is null then 'No dated assessment'
            when risk_level is null then 'Unknown risk level'
            else cast(risk_level as varchar)
        end as risk_bucket_name,
        case when latest_assessment_date is not null
            then try_to_double(cast(current_risk_score as varchar))
        end as risk_score,
        case when latest_assessment_date is not null
            then try_to_double(cast(fraud_probability as varchar))
        end as fraud_probability
    from {{ ref('int_customers__latest_assessment') }}

)

select
    risk_bucket_key,
    min(risk_bucket_name) as risk_bucket_name,
    count(*) as customer_count,
    avg(risk_score) as average_risk_score,
    avg(fraud_probability) as average_fraud_probability
from bucketed_customers
group by risk_bucket_key
