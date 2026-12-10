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
        cast(_loaded_at as timestamp_ntz(6)) as synced_at,

        -- Keep raw narrative handling in staging. The redacted derivative is still sensitive.
        regexp_replace(
            regexp_replace(
                regexp_replace(
                    c_desc,
                    $$[[:alnum:].!#$%&'*+/=?^_`{|}~-]+[[:blank:]]*@[[:blank:]]*[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,63}$$,
                    '[EMAIL]'
                ),
                $$[[:alnum:].!#$%&'*+/=?^_`{|}~-]+[[:blank:]]*@[[:blank:]]*[[:alnum:]-]+([.][[:alnum:]-]+)*[[:blank:]]*[.][[:blank:]]*[[:alpha:]]{2,63}$$,
                '[EMAIL]'
            ),
            $$([+][[:blank:]]*[0-9]([[:blank:].()–—-]*[0-9]){7,14}|\b[0-9]{10,}\b|(1[[:blank:].–—-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:blank:].–—-]*[0-9]{3}[[:blank:].–—-]*[0-9]{4}|\b([0-9]{3}[-.–—][0-9]{4}|[0-9]{5}[-–—][0-9]{5})\b)([[:blank:]]*(extension|ext[.]?|x|#)[[:blank:]]*[0-9]{1,6})?$$,
            '[PHONE]',
            1,
            0,
            'i'
        ) as narrative_redacted

    from source

)

select * from renamed
