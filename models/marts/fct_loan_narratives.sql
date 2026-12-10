{{ config(materialized='table') }}

{% set borrower_marker = 'Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{1,2}/[0-9]{1,2}/[0-9]{2}[[:space:]]*(>|&gt;)' %}
{% set email_pattern = "[[:alnum:]_.%+!#$&''*/=?^`{|}~-]+@[[:alnum:]-]+([.][[:alnum:]-]+)+" %}
{% set phone_pattern = '([+][0-9]([[:space:].()-]*[0-9]){6,14}|([+]?1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4})([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]+)?' %}

with loans as (

    select
        cast(id as number(38, 0)) as loan_id,
        coalesce(cast(grade as varchar), 'Unknown') as grade_name,
        cast(loan_status as varchar) as loan_status,
        cast(purpose as varchar) as purpose,
        try_to_date(cast(issue_d as varchar), 'MON-YY') as issue_month,
        cast(c_desc as varchar) as original_text
    from {{ ref('stg_financial_services__loan') }}
    where c_desc is not null

),

without_markup as (

    select
        *,
        -- Keep block boundaries apart; remove inline tags so split contacts are detectable.
        regexp_replace(
            regexp_replace(
                regexp_replace(original_text, '{{ borrower_marker }}', '', 1, 0, 'i'),
                '</?(br|p|div|li)([[:space:]/][^>]*)?>', ' ', 1, 0, 'i'
            ),
            '<[^>]*>', ''
        ) as plain_text
    from loans

),

normalized as (

    select
        *,
        regexp_replace(
            regexp_replace(
                regexp_replace(
                    regexp_replace(plain_text, '{{ borrower_marker }}', '', 1, 0, 'i'),
                    '&(nbsp|#0*160|#x0*a0);', ' ', 1, 0, 'i'
                ),
                '&(commat|#0*64|#x0*40);', '@', 1, 0, 'i'
            ),
            '&(period|#0*46|#x0*2e);', '.', 1, 0, 'i'
        ) as text_to_scan
    from without_markup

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
                regexp_replace(text_to_scan, '{{ email_pattern }}', '[redacted]'),
                '{{ phone_pattern }}', '[redacted]', 1, 0, 'i'
            ),
            '[[:space:]]+', ' '
        )) as narrative_text,
        (
            regexp_instr(original_text, '{{ email_pattern }}') > 0
            or regexp_instr(original_text, '{{ phone_pattern }}', 1, 1, 0, 'i') > 0
            or regexp_instr(text_to_scan, '{{ email_pattern }}') > 0
            or regexp_instr(text_to_scan, '{{ phone_pattern }}', 1, 1, 0, 'i') > 0
        ) as was_redacted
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
where narrative_text <> ''
