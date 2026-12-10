{{ config(materialized='table') }}

{% set email_pattern = '[[:alnum:]_.%+!-]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}' %}
{% set phone_pattern = '([+]?[0-9]{1,3}[[:space:].-]*)?([(][0-9]{2,4}[)]|[0-9]{2,4})[[:space:].-]*[0-9]{3,4}[[:space:].-]*[0-9]{4}|[0-9]{3}[-. ][0-9]{4}' %}

with borrower_text as (

    select
        cast(id as number(38, 0)) as loan_id,
        coalesce(cast(grade as varchar), 'Unknown') as grade_name,
        cast(loan_status as varchar) as loan_status,
        cast(purpose as varchar) as purpose,
        try_to_date(cast(issue_d as varchar), 'MON-YY') as issue_month,
        cast(c_desc as varchar) as original_text
    from {{ ref('stg_financial_services__loan') }}
    where nullif(trim(cast(c_desc as varchar)), '') is not null

),

cleaned as (

    select
        *,
        regexp_replace(
            regexp_replace(
                regexp_replace(original_text, '&nbsp;|&#160;', ' ', 1, 0, 'i'),
                '<[^>]*>', ''
            ),
            'Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{1,2}/[0-9]{1,2}/[0-9]{2,4}[[:space:]]*>[[:space:]]*',
            '', 1, 0, 'i'
        ) as cleaned_text
    from borrower_text

),

normalized as (

    select
        *,
        regexp_replace(
            regexp_replace(cleaned_text, '&commat;|&#0*64;|&#x0*40;', '@', 1, 0, 'i'),
            '&period;|&#0*46;|&#x0*2e;', '.', 1, 0, 'i'
        ) as normalized_text
    from cleaned

),

redacted as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        trim(regexp_replace(
            regexp_replace(
                regexp_replace(normalized_text, '{{ email_pattern }}', '[redacted]'),
                '{{ phone_pattern }}', '[redacted]'
            ), '[[:space:]]+', ' '
        )) as narrative_text,
        regexp_instr(original_text, '{{ email_pattern }}') > 0
            or regexp_instr(original_text, '{{ phone_pattern }}') > 0
            or regexp_instr(normalized_text, '{{ email_pattern }}') > 0
            or regexp_instr(normalized_text, '{{ phone_pattern }}') > 0 as was_redacted
    from normalized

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
where nullif(narrative_text, '') is not null
