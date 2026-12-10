{{ config(materialized='table') }}

{% set email_pattern = loan_narrative_email_pattern() %}
{% set phone_pattern = loan_narrative_phone_pattern() %}

with loans as (

    select
        cast(id as number(38, 0)) as loan_id,
        coalesce(cast(grade as varchar), 'Unknown') as grade_name,
        cast(loan_status as varchar) as loan_status,
        cast(purpose as varchar) as purpose,
        try_to_date(cast(issue_d as varchar), 'MON-YY') as issue_month,
        cast(c_desc as varchar) as original_text
    from {{ ref('stg_financial_services__loan') }} as loans
    where c_desc is not null

),

without_html as (

    select
        *,
        -- Preserve word breaks for block tags and join fragments split by inline tags.
        regexp_replace(
            regexp_replace(original_text, '</?(br|p|div|li)([[:space:]][^>]*)?/?>', ' ', 1, 0, 'i'),
            '<[^>]*>', ''
        ) as plain_text
    from loans

),

normalized as (

    select
        *,
        regexp_replace(
            regexp_replace(plain_text, '&nbsp;|&#0*160;|&#x0*a0;', ' ', 1, 0, 'i'),
            'Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{2}/[0-9]{2}/[0-9]{2}[[:space:]]*(>|&gt;)',
            ' ', 1, 0, 'i'
        ) as cleaned_text
    from without_html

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
                regexp_replace(cleaned_text, {{ email_pattern }}, '[redacted]', 1, 0, 'i'),
                {{ phone_pattern }}, '[redacted]', 1, 0, 'i'
            ),
            '[[:space:]]+', ' '
        )) as narrative_text,
        (
            regexp_instr(original_text, {{ email_pattern }}, 1, 1, 0, 'i') > 0
            or regexp_instr(original_text, {{ phone_pattern }}, 1, 1, 0, 'i') > 0
            or regexp_instr(cleaned_text, {{ email_pattern }}, 1, 1, 0, 'i') > 0
            or regexp_instr(cleaned_text, {{ phone_pattern }}, 1, 1, 0, 'i') > 0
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