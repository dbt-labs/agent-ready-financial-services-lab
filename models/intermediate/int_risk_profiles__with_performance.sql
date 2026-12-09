-- One row per risk profile (customer, institution, product), with its performance metrics
-- and the institution it belongs to.

with profiles as (

    select * from {{ ref('stg_financial_services__risk_assess_risk_profiles') }}

),

performance as (

    select * from {{ ref('stg_financial_services__risk_assess_performance_metrics') }}

),

institutions as (

    select * from {{ ref('stg_financial_services__risk_assess_financial_institutions') }}

)

select
    profiles.risk_profile_id,
    profiles.customer_id,
    profiles.institution_id,
    institutions.institution_name,
    institutions.institution_type,
    institutions.region,
    profiles.product_type,
    profiles.risk_pattern,
    profiles.base_risk_score,
    profiles.total_exposure,
    profiles.relationship_length_months,
    performance.avg_risk_score,
    performance.risk_trend,
    performance.approval_percentage,
    performance.avg_fraud_probability,
    performance.customer_value_category

from profiles
left join performance
    on profiles.customer_id = performance.customer_id
    and profiles.institution_id = performance.institution_id
    and profiles.product_type = performance.product_type
left join institutions
    on profiles.institution_id = institutions.institution_id
