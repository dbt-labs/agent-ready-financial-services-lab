{{ config(materialized='table') }}

{% set email_pattern = "[[:alnum:]_.%+'-]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}" %}
{% set phone_pattern = '([+][0-9]{1,3}[[:space:].-]*([(][0-9]{1,5}[)]|[0-9])([[:space:].-]*[0-9]){6,12}|([+]?1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4})([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]{1,6})?' %}
{% set contact_pattern = '(' ~ email_pattern ~ '|' ~ phone_pattern ~ ')' %}

with loans as (

    select
        cast(id as number(38, 0)) as loan_id,
        coalesce(cast(grade as varchar), 'Unknown') as grade_name,
        cast(loan_status as varchar) as loan_status,
        cast(purpose as varchar) as purpose,
        try_to_date(cast(issue_d as varchar), 'MON-YY') as issue_month,
        cast(c_desc as varchar) as original_text
    from {{ ref('stg_financial_services__loan') }}
    where regexp_instr(cast(c_desc as varchar), '[^[:space:]]') > 0

), without_headers as (

    select
        *,
        regexp_replace(
            original_text,
            'Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{2}/[0-9]{2}/[0-9]{2}[[:space:]]*(>|&gt;)',
            '', 1, 0, 'i'
        ) as content_text
    from loans

), without_html as (

    select
        *,
        -- Preserve word breaks from block tags while joining text split by inline tags.
        regexp_replace(
            regexp_replace(content_text, '</?(br|p|div|li)([[:space:]][^>]*)?/?[[:space:]]*>', ' ', 1, 0, 'i'),
            '<(/?[[:alpha:]]|!)[^>]*>|&nbsp;|&#160;|&#x0*a0;', '', 1, 0, 'i'
        ) as plain_text
    from without_headers

), redacted as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        trim(regexp_replace(
            regexp_replace(plain_text, $${{ contact_pattern }}$$, '[redacted]', 1, 0, 'i'),
            '[[:space:]]+', ' '
        )) as narrative_text,
        regexp_instr(original_text, $${{ contact_pattern }}$$, 1, 1, 0, 'i') > 0
            or regexp_instr(plain_text, $${{ contact_pattern }}$$, 1, 1, 0, 'i') > 0 as was_redacted
    from without_html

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
