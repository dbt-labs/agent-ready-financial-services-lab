{{ config(materialized='table') }}

{% set email_pattern = "[[:alnum:]_.%+!#$&'*/=?^{}|~-]+@[[:alnum:]-]+([.][[:alnum:]-]+)+" %}
{% set phone_pattern = '([+][[:space:]]*)?[(]?[0-9]([[:space:].()–—-]*[0-9]){6,14}([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]{1,6})?' %}
{% set borrower_prefix = 'Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{1,2}/[0-9]{1,2}/[0-9]{2}[[:space:]]*(>|&gt;)' %}

with source_narratives as (

    select
        cast(id as number(38, 0)) as loan_id,
        coalesce(cast(grade as varchar), 'Unknown') as grade_name,
        cast(loan_status as varchar) as loan_status,
        cast(purpose as varchar) as purpose,
        try_to_date(cast(issue_d as varchar), 'MON-YY') as issue_month,
        regexp_replace(c_desc, $${{ borrower_prefix }}$$, ' ', 1, 0, 'i') as original_text
    from {{ ref('stg_financial_services__loan') }}
    where nullif(trim(c_desc), '') is not null

),

html_stripped as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        original_text,
        regexp_replace(
            regexp_replace(original_text, '</?(br|p|div|li)([[:space:]][^>]*)?/?>', ' ', 1, 0, 'i'),
            '<[^>]*>',
            ''
        ) as plain_text
    from source_narratives

),

normalized as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        original_text,
        regexp_replace(
            regexp_replace(
                regexp_replace(plain_text, '&nbsp;|&#160;|&#x0*a0;', ' ', 1, 0, 'i'),
                '&commat;|&#0*64;|&#x0*40;', '@', 1, 0, 'i'
            ),
            '&period;|&#0*46;|&#x0*2e;', '.', 1, 0, 'i'
        ) as plain_text
    from html_stripped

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
                regexp_replace(plain_text, $${{ email_pattern }}$$, '[redacted]'),
                $${{ phone_pattern }}$$, '[redacted]', 1, 0, 'i'
            ),
            '[[:space:]]+', ' '
        )) as narrative_text,
        (
            regexp_instr(original_text, $${{ email_pattern }}$$) > 0
            or regexp_instr(original_text, $${{ phone_pattern }}$$, 1, 1, 0, 'i') > 0
            or regexp_instr(plain_text, $${{ email_pattern }}$$) > 0
            or regexp_instr(plain_text, $${{ phone_pattern }}$$, 1, 1, 0, 'i') > 0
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
