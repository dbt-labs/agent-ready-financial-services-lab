{{ config(materialized='table') }}

-- One row per loan with a borrower narrative, redacted for public use.
-- Narratives are borrower claims, not verified facts.

{%- set email_pattern = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}' -%}
{%- set phone_pattern = '[(]?[0-9]{3}[)]?[ .-]?[0-9]{3}[ .-]?[0-9]{4}' %}

with loans as (

    select
        id,
        grade,
        loan_status,
        purpose,
        issue_d,
        cast(c_desc as varchar) as c_desc
    from {{ ref('stg_financial_services__loan') }}
    where c_desc is not null
      and trim(cast(c_desc as varchar)) <> ''

),

-- a. remove "Borrower added on mm/dd/yy >" prefixes
step_a as (
    select *, regexp_replace(c_desc, 'Borrower added on [0-9]{1,2}/[0-9]{1,2}/[0-9]{2,4} >', '') as txt
    from loans
),

-- b. remove HTML tags
step_b as (
    select * exclude (txt), regexp_replace(txt, '<[^>]+>', ' ') as txt
    from step_a
),

-- c. redact email addresses
step_c as (
    select * exclude (txt), regexp_replace(txt, '{{ email_pattern }}', '[redacted]') as txt
    from step_b
),

-- d. redact phone numbers
step_d as (
    select * exclude (txt), regexp_replace(txt, '{{ phone_pattern }}', '[redacted]') as txt
    from step_c
),

-- e. collapse whitespace and trim, then re-apply redaction: collapsing can join
--    digit groups (e.g. double spaces or newlines) into a new phone-number match.
step_e as (
    select
        * exclude (txt),
        trim(
            regexp_replace(
                regexp_replace(
                    trim(regexp_replace(txt, '[[:space:]]+', ' ')),
                    '{{ email_pattern }}', '[redacted]'
                ),
                '{{ phone_pattern }}', '[redacted]'
            )
        ) as narrative_text
    from step_d
)

select
    cast(id as number(38, 0)) as loan_id,
    coalesce(cast(grade as varchar), 'Unknown') as grade_name,
    cast(loan_status as varchar) as loan_status,
    cast(purpose as varchar) as purpose,
    cast(try_to_date(cast(issue_d as varchar), 'MON-YY') as date) as issue_month,
    cast(narrative_text as varchar) as narrative_text,
    cast(length(narrative_text) as number(38, 0)) as narrative_length,
    cast(
        regexp_instr(c_desc, '{{ email_pattern }}') > 0
        or regexp_instr(c_desc, '{{ phone_pattern }}') > 0
        as boolean
    ) as was_redacted
from step_e
-- f. drop rows that are empty after cleaning
where narrative_text is not null
  and narrative_text <> ''
