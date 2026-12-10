{{ config(materialized='table') }}

{# Keep these patterns in sync with tests/assert_narratives_redacted.sql. #}
{% set email_pattern %}[a-z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-z0-9]([a-z0-9-]*[a-z0-9])?([.][a-z0-9]([a-z0-9-]*[a-z0-9])?)+{% endset %}
{% set phone_pattern %}([+][0-9]([[:space:].()-]*[0-9]){7,14}|([+]?1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}|[0-9]{3}[[:space:].-]+[0-9]{4})([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]+)?{% endset %}

with loan_narratives as (

    select
        cast(id as number(38, 0)) as loan_id,
        coalesce(cast(grade as varchar), 'Unknown') as grade_name,
        cast(loan_status as varchar) as loan_status,
        cast(purpose as varchar) as purpose,
        try_to_date(issue_d, 'MON-YY') as issue_month,
        c_desc as raw_narrative
    from {{ ref('stg_financial_services__loan') }}
    where c_desc is not null

),

prepared as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        regexp_instr(raw_narrative, $${{ email_pattern }}|{{ phone_pattern }}$$, 1, 1, 0, 'i') > 0 as was_redacted,
        regexp_replace(
            raw_narrative,
            'Borrower added on[[:space:]]+[0-9]{1,2}/[0-9]{1,2}/[0-9]{2,4}[[:space:]]*>[[:space:]]*',
            '', 1, 0, 'i'
        ) as without_prefixes
    from loan_narratives

),

redacted as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        regexp_replace(
            regexp_replace(
                without_prefixes,
                '<[^>]+>',

                '', 1, 0, 'i'
            ),
            $${{ email_pattern }}|{{ phone_pattern }}$$,
            '[redacted]', 1, 0, 'i'
        ) as redacted_text,
        was_redacted
    from prepared

),

cleaned as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        trim(regexp_replace(redacted_text, '[[:space:]]+', ' ')) as narrative_text,
        was_redacted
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
from cleaned
where narrative_text is not null
    and narrative_text <> ''
