with customers as (

    select
        coalesce(risk_level, 'Unknown') as risk_level,
        credit_score,
        fraud_probability,
        is_anomaly
    from {{ ref('int_customers__latest_assessment') }}

)

select
    risk_level,
    count(*) as customer_count,
    avg(credit_score) as avg_credit_score,
    avg(fraud_probability) as avg_fraud_probability,
    count(case when is_anomaly then 1 end) as anomaly_count
from customers
group by risk_level
