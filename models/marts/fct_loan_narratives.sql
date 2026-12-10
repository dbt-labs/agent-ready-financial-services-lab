{{ config(materialized='table') }}

{%- set email_pattern = "$$[[:alnum:]_%+!#$&'*+/=?^`{|}~-]+([.][[:alnum:]_%+!#$&'*+/=?^`{|}~-]+)*@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}$$" -%}
{%- set phone_pattern = '$$(([+]?1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}|[+][1-9]([(]?[[:space:].-]*[0-9][)]?){6,14})([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]+)?$$' -%}

with source as (

    select
        cast(id as number(38, 0)) as loan_id,
        coalesce(cast(grade as varchar), 'Unknown') as grade_name,
        cast(loan_status as varchar) as loan_status,
        cast(purpose as varchar) as purpose,
        try_to_date(cast(issue_d as varchar), 'MON-YY') as issue_month,
        cast(c_desc as varchar) as original_text
    from {{ ref('stg_financial_services__loan') }}
    where c_desc is not null

), plain_text as (

    select
        *,
        regexp_replace(
            regexp_replace(
                regexp_replace(original_text, '</?(br|p|div|li)([[:space:]/][^<>]*)?>', ' ', 1, 0, 'i'),
                '<[^<>]*>', ''
            ),
            '&(nbsp|#160|#x[aA]0);', ' ', 1, 0, 'i'
        ) as text_without_tags
    from source

), cleaned as (

    select
        *,
        regexp_replace(
            text_without_tags,
            '(Borrower|[0-9]+)[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{2}/[0-9]{2}/[0-9]{2}[[:space:]]*(>|&gt;)',

            ' ', 1, 0, 'i'
        ) as text_before_redaction
    from plain_text

), redacted as (

    select
        *,
        regexp_replace(
            regexp_replace(text_before_redaction, {{ email_pattern }}, '[redacted]', 1, 0, 'i'),
            {{ phone_pattern }}, '[redacted]', 1, 0, 'i'
        ) as text_after_redaction
    from cleaned

), finalized as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        trim(regexp_replace(text_after_redaction, '[[:space:]]+', ' ')) as narrative_text,
        text_before_redaction <> text_after_redaction
            or regexp_instr(original_text, {{ email_pattern }}, 1, 1, 0, 'i') > 0
            or regexp_instr(original_text, {{ phone_pattern }}, 1, 1, 0, 'i') > 0 as was_redacted
    from redacted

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
from finalized
where narrative_text <> ''
