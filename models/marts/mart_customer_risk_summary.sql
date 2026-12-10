{{ config(materialized='table') }}

select
    risk_level,
    count(*) as customer_count,
    avg(try_to_double(cast(credit_score as varchar))) as avg_credit_score,
    avg(try_to_double(cast(fraud_probability as varchar))) as avg_fraud_probability,
    count(case when try_to_boolean(cast(is_anomaly as varchar)) then 1 end) as anomaly_count
from {{ ref('int_customers__latest_assessment') }}
where risk_level is not null
group by risk_level