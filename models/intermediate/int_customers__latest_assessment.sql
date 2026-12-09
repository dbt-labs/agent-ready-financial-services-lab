-- One row per customer: the customer's profile and their most recent monthly risk assessment.
-- customer_name is personal data and is not selected.

with customers as (

    select * from {{ ref('stg_financial_services__risk_assess_customers') }}

),

latest_assessment as (

    select *
    from {{ ref('stg_financial_services__risk_assess_monthly_assessments') }}
    qualify row_number() over (partition by customer_id order by assessment_date desc, assessment_id desc) = 1

)

select
    customers.customer_id,
    customers.segment,
    customers.income_bracket,
    customers.credit_score,
    customers.credit_score_range,
    customers.debt_to_income_ratio,
    customers.has_previous_bankruptcy,
    latest_assessment.institution_id,
    latest_assessment.assessment_date as latest_assessment_date,
    latest_assessment.current_risk_score,
    latest_assessment.risk_level,
    latest_assessment.fraud_probability,
    latest_assessment.approval_recommendation,
    latest_assessment.is_anomaly

from customers
left join latest_assessment
    on customers.customer_id = latest_assessment.customer_id
