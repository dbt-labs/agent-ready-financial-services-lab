-- One row per loan, with clean types. Text amounts, rates and dates from the source become
-- numbers and dates here, so every mart computes on the same values.
-- No personal-data column from staging is selected.

with loans as (

    select
        id,
        grade,
        sub_grade,
        loan_status,
        purpose,
        home_ownership,
        addr_state,
        term,
        issue_d,
        loan_amnt,
        funded_amnt,
        int_rate,
        annual_inc,
        dti,
        synced_at
    from {{ ref('stg_financial_services__loan') }}

)

select
    cast(id as number(38, 0)) as loan_id,

    -- A real grade and a missing grade must never collide, so the key keeps them apart.
    case when grade is null then 'missing:' else 'value:' || cast(grade as varchar) end as grade_key,
    coalesce(cast(grade as varchar), 'Unknown') as grade_name,
    cast(sub_grade as varchar) as sub_grade,

    cast(loan_status as varchar) as loan_status,
    cast(purpose as varchar) as purpose,
    cast(home_ownership as varchar) as home_ownership,
    cast(addr_state as varchar) as addr_state,
    try_to_number(trim(replace(cast(term as varchar), 'months', ''))) as term_months,
    cast(try_to_date(cast(issue_d as varchar), 'MON-YY') as date) as issue_month,

    -- Original amount at issue, in USD. Not an outstanding balance.
    try_to_double(cast(loan_amnt as varchar)) as loan_amount,
    try_to_double(cast(funded_amnt as varchar)) as funded_amount,
    try_to_double(replace(cast(int_rate as varchar), '%', '')) / 100.0 as interest_rate,
    try_to_double(cast(annual_inc as varchar)) as annual_income,
    try_to_double(cast(dti as varchar)) as debt_to_income,

    synced_at

from loans
