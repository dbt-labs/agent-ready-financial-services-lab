with source as (

    -- In a real project this reads source('financial_services', 'risk_assess_financial_institutions'), the table your ingestion tool lands.
    select * from {{ ref('risk_assess_financial_institutions') }}

),

renamed as (

    select
        institution_id,
        institution_name,
        institution_type,
        institution_size,
        region,
        assets_under_management_billions,
        years_in_operation,
        risk_appetite,
        regulatory_rating,
        customer_base_millions,
        digital_maturity_score,
        primary_risk_model,
        avg_customer_lifetime_years,
        fraud_loss_percentage,
        default_rate_percentage,
        cast(_loaded_at as timestamp_ntz(6)) as synced_at

    from source

)

select * from renamed
