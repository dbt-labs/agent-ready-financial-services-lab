{{ config(materialized='table') }}

{% set email_pattern = "[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+([.][A-Za-z0-9-]+)*[.][A-Za-z]{2,}" %}
{% set phone_pattern = '[+][0-9]([[:space:].()-]*[0-9]){6,14}|([+]?1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}|[0-9]{3}[.-][0-9]{4}' %}

with borrower_narratives as (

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
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        regexp_instr(original_text, $${{ email_pattern }}$$) > 0
            or regexp_instr(original_text, $${{ phone_pattern }}$$) > 0
            as original_contains_contact,
        regexp_replace(
            regexp_replace(
                original_text,
                $$</?(br|p|div)([[:space:]][^>]*)?[[:space:]]*/?>$$,
                ' ',
                1,
                0,
                'i'
            ),
            $$<[^>]+>$$,
            ''
        ) as text_without_markup
    from borrower_narratives

),

without_prefixes as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        original_contains_contact,
        regexp_replace(
            regexp_replace(text_without_markup, $$&nbsp;|&#160;$$, ' ', 1, 0, 'i'),
            $$Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{1,2}/[0-9]{1,2}/[0-9]{2}[[:space:]]*(>|&gt;)$$,
            ' ',
            1,
            0,
            'i'
        ) as cleaned_text
    from without_markup

),

redacted as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        original_contains_contact,
        cleaned_text,
        regexp_replace(
            regexp_replace(cleaned_text, $${{ email_pattern }}$$, '[redacted]'),
            $${{ phone_pattern }}$$,
            '[redacted]'
        ) as redacted_text
    from without_prefixes

),

normalized as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        trim(regexp_replace(redacted_text, $$[[:space:]]+$$, ' ')) as narrative_text,
        original_contains_contact or cleaned_text <> redacted_text as was_redacted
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
from normalized
where narrative_text <> ''
