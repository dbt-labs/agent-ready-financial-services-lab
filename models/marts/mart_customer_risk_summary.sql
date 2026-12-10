with customers as (

    select
        latest_assessment_date,
        nullif(trim(cast(risk_level as varchar)), '') as risk_level,
        try_to_double(cast(current_risk_score as varchar)) as latest_risk_score
    from {{ ref('int_customers__latest_assessment') }}

),

classified as (

    select
        case
            when latest_assessment_date is null then 'unassessed:'
            when risk_level is null then 'missing:'
            else 'value:' || risk_level
        end as risk_level_key,
        case
            when latest_assessment_date is null then 'No dated assessment'
            when risk_level is null then 'Unknown risk level'
            else risk_level
        end as risk_level_name,
        latest_assessment_date,
        latest_risk_score
    from customers

)

select
    risk_level_key,
    risk_level_name,
    count(*) as customer_count,
    count(latest_assessment_date) as assessed_customer_count,
    avg(case when latest_assessment_date is not null then latest_risk_score end) as average_latest_risk_score
from classified
group by risk_level_key, risk_level_name
