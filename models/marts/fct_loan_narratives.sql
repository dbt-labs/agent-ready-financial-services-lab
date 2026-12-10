{{ config(materialized='table') }}

{% set email_pattern = "[[:alnum:]_.%+!#$&'*+/=?^`{|}~-]+@[[:alnum:]-]+([.][[:alnum:]-]+)+" %}
{% set phone_pattern = '([+][0-9]([[:space:]().-]*[0-9]){7,14}|(1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}|[0-9]{3}[ .-][0-9]{4})([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]+)?' %}

with staged as (

    select
        cast(id as number(38, 0)) as loan_id,
        coalesce(cast(grade as varchar), 'Unknown') as grade_name,
        cast(loan_status as varchar) as loan_status,
        cast(purpose as varchar) as purpose,
        try_to_date(cast(issue_d as varchar), 'MON-YY') as issue_month,
        cast(c_desc as varchar) as original_text
    from {{ ref('stg_financial_services__loan') }}
    where nullif(trim(cast(c_desc as varchar)), '') is not null

), without_markup as (

    select
        *,
        trim(regexp_replace(
            regexp_replace(
                regexp_replace(original_text, $$Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{2}/[0-9]{2}/[0-9]{2}[[:space:]]*(>|&gt;)$$, ' ', 1, 0, 'i'),
                $$<[/!]?[[:alpha:]!][^>]*>$$, ' '
            ),
            $$[[:space:]]+$$, ' '
        )) as plain_text
    from staged

), redacted as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        trim(regexp_replace(
            regexp_replace(
                regexp_replace(plain_text, $${{ email_pattern }}$$, '[redacted]', 1, 0, 'i'),
                $${{ phone_pattern }}$$, '[redacted]', 1, 0, 'i'
            ),
            $$[[:space:]]+$$, ' '
        )) as narrative_text,
        (
            regexp_instr(original_text, $${{ email_pattern }}$$, 1, 1, 0, 'i') > 0
            or regexp_instr(original_text, $${{ phone_pattern }}$$, 1, 1, 0, 'i') > 0
            or regexp_instr(plain_text, $${{ email_pattern }}$$, 1, 1, 0, 'i') > 0
            or regexp_instr(plain_text, $${{ phone_pattern }}$$, 1, 1, 0, 'i') > 0
        ) as was_redacted
    from without_markup

)

select
    loan_id,
    grade_name,
    loan_status,
    purpose,
    issue_month,
    narrative_text,
    cast(length(narrative_text) as number(38, 0)) as narrative_length,
    was_redacted
from redacted
where narrative_text <> ''
