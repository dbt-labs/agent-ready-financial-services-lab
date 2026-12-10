with latest_assessments as (

    select
        coalesce(cast(risk_level as varchar), 'Unknown') as risk_level,
        try_to_double(cast(credit_score as varchar)) as credit_score,
        try_to_double(cast(fraud_probability as varchar)) as fraud_probability,
        try_to_boolean(cast(is_anomaly as varchar)) as is_anomaly
    from {{ ref('int_customers__latest_assessment') }}

)

select
    risk_level,
    count(*) as customer_count,
    avg(credit_score) as avg_credit_score,
    avg(fraud_probability) as avg_fraud_probability,
    count(case when is_anomaly then 1 end) as anomaly_count
from latest_assessments
group by risk_level

