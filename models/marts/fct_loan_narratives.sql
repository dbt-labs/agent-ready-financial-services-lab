{{ config(materialized='table') }}

{% set email = '[[:alnum:]_%+.-]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}' %}
{% set phone = '(^|[^[:alnum:]$])([+][1-9][0-9]{0,2}[ .-]*[(]?[0-9]{2,4}[)]?[ .-]*[0-9]{3,4}[ .-]*[0-9]{4}|([+]?1[ .-]*)?([(][0-9]{3}[)]|[0-9]{3})[ .-]*[0-9]{3}[ .-]*[0-9]{4})($|[^[:alnum:]])' %}

with borrower_text as (

    select
        cast(id as number(38,0)) as loan_id,
        c_desc as original_text
    from {{ ref('stg_financial_services__loan') }}
    where nullif(regexp_replace(c_desc, '[[:space:]]', ''), '') is not null

), observations as (

    select loan_id, grade_name, loan_status, purpose, issue_month
    from {{ ref('fct_loan_observations') }}

), html_removed as (

    select
        loan_id,
        original_text,
        regexp_replace(
            regexp_replace(original_text, '</?[[:alpha:]][[:alnum:]:-]*([[:space:]][^>]*)?/>|</?[[:alpha:]][[:alnum:]:-]*([[:space:]][^>]*)?>', ' '),
            '&nbsp;|&#160;|&#xA0;', ' ', 1, 0, 'i'
        ) as plain_text
    from borrower_text

), normalized as (

    select
        loan_id,
        original_text,
        regexp_replace(
            plain_text,
            'Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{1,2}/[0-9]{1,2}/[0-9]{2}[[:space:]]*(>|&gt;)',
            ' ', 1, 0, 'i'
        ) as cleaned_text
    from html_removed

), emails_removed as (

    select
        loan_id,
        original_text,
        cleaned_text,
        regexp_replace(cleaned_text, '{{ email }}', '[redacted]') as no_email
    from normalized

), contacts_removed as (

    select
        loan_id,
        original_text,
        cleaned_text,
        -- Preserve punctuation on both sides; a second pass handles adjacent phones
        -- whose matches share a delimiter. Snowflake's replacement uses capture groups.
        regexp_replace(
            regexp_replace(no_email, '{{ phone }}', chr(92) || '1[redacted]' || chr(92) || '5'),
            '{{ phone }}', chr(92) || '1[redacted]' || chr(92) || '5'
        ) as redacted_text
    from emails_removed

), finalized as (

    select
        loan_id,
        trim(regexp_replace(redacted_text, '[[:space:]]+', ' ')) as narrative_text,
        redacted_text <> cleaned_text
        or regexp_instr(original_text, '{{ email }}') > 0
        or regexp_instr(original_text, '{{ phone }}') > 0 as was_redacted
    from contacts_removed

)

select
    finalized.loan_id,
    observations.grade_name,
    observations.loan_status,
    observations.purpose,
    observations.issue_month,
    finalized.narrative_text,
    cast(length(finalized.narrative_text) as number(38,0)) as narrative_length,
    finalized.was_redacted
from finalized
left join observations on finalized.loan_id = observations.loan_id
where finalized.narrative_text <> ''
