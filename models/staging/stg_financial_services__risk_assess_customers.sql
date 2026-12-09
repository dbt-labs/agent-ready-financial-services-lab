with source as (

    -- In a real project this reads source('financial_services', 'risk_assess_customers'), the table your ingestion tool lands.
    select * from {{ ref('risk_assess_customers') }}

),

renamed as (

    select
        customer_id,
        customer_name,
        segment,
        annual_income,
        income_bracket,
        credit_score,
        credit_score_range,
        education_level,
        employment_sector,
        years_of_credit_history,
        debt_to_income_ratio,
        num_credit_accounts,
        num_delinquencies_last_2_years,
        is_homeowner,
        num_recent_inquiries,
        has_previous_bankruptcy,
        cast(_loaded_at as timestamp_ntz(6)) as synced_at

    from source

)

select * from renamed
