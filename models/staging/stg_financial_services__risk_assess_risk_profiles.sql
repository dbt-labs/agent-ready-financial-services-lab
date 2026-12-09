with source as (

    -- In a real project this reads source('financial_services', 'risk_assess_risk_profiles'), the table your ingestion tool lands.
    select * from {{ ref('risk_assess_risk_profiles') }}

),

renamed as (

    select
        risk_profile_id,
        customer_id,
        institution_id,
        product_type,
        risk_pattern,
        base_risk_score,
        total_exposure,
        relationship_length_months,
        products_held,
        primary_risk_factors,
        risk_factor_weights,
        repayment_history_score,
        collateral_quality_score,
        recent_transaction_volatility,
        liquidity_ratio,
        projected_cash_flow_rating,
        cast(_loaded_at as timestamp_ntz(6)) as synced_at

    from source

)

select * from renamed
