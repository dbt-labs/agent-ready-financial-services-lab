with source as (

    -- In a real project this reads source('financial_services', 'risk_assess_performance_metrics'), the table your ingestion tool lands.
    select * from {{ ref('risk_assess_performance_metrics') }}

),

renamed as (

    select
        performance_id,
        customer_id,
        institution_id,
        product_type,
        avg_risk_score,
        risk_score_volatility,
        risk_trend_percentage,
        risk_trend,
        avg_monthly_transaction_volume,
        total_transaction_volume,
        transaction_volatility,
        most_common_recommendation,
        approval_percentage,
        anomaly_percentage,
        avg_fraud_probability,
        risk_adjusted_return,
        customer_value_score,
        customer_value_category,
        risk_assessment_accuracy,
        optimization_priority,
        optimization_opportunity,
        total_exposure,
        cast(_loaded_at as timestamp_ntz(6)) as synced_at

    from source

)

select * from renamed
