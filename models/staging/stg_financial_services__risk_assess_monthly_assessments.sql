with source as (

    -- In a real project this reads source('financial_services', 'risk_assess_monthly_assessments'), the table your ingestion tool lands.
    select * from {{ ref('risk_assess_monthly_assessments') }}

),

renamed as (

    select
        assessment_id,
        customer_id,
        institution_id,
        assessment_date,
        assessment_month,
        assessment_year,
        current_risk_score,
        risk_level,
        monthly_transaction_volume,
        transaction_count,
        approval_recommendation,
        approval_confidence,
        primary_explanation_factors,
        fraud_probability,
        is_anomaly,
        anomaly_type,
        risk_change_from_previous,
        cast(_loaded_at as timestamp_ntz(6)) as synced_at

    from source

)

select * from renamed
