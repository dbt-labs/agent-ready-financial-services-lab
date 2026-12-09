with source as (

    -- In a real project this reads source('financial_services', 'loan'), the table your ingestion tool lands.
    -- Today the loan seed stands in for it.
    select * from {{ ref('loan') }}

),

renamed as (

    select
        id,
        member_id,
        loan_amnt,
        funded_amnt,
        term,
        int_rate,
        installment,
        grade,
        sub_grade,
        emp_title,
        emp_length,
        home_ownership,
        annual_inc,
        verification_status,
        issue_d,
        loan_status,
        purpose,
        title,
        c_desc,
        zip_code,
        addr_state,
        dti,
        delinq_2yrs,
        earliest_cr_line,
        open_acc,
        pub_rec,
        revol_bal,
        revol_util,
        total_acc,
        dl,
        drivers_license,
        ssn,
        social_security_number,
        ssnumber,
        ssnumber1,
        cast(_loaded_at as timestamp_ntz(6)) as synced_at

    from source

)

select * from renamed
