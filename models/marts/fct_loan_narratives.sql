{{ config(materialized='table') }}

with patterns as (

    select
        $$Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{1,2}/[0-9]{1,2}/[0-9]{2}[[:space:]]*(>|&gt;)$$ as prefix_pattern,
        $$[^[:space:]<>@]+@[[:alnum:]-]+([.][[:alnum:]-]+)+$$ as email_pattern,
        $$([+][0-9]{1,3}([ .()-]*[0-9]){7,14}|([+]?[1][ .-]*)?([(][0-9]{3}[)]|[0-9]{3})[ .-]*[0-9]{3}[ .-]*[0-9]{4}|[0-9]{3}[ .-][0-9]{4})([[:space:]]*(ext[.]?|x)[[:space:]]*[0-9]{1,6})?$$ as phone_pattern

),

source_narratives as (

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

without_markup as (

    select
        source_narratives.*,
        regexp_replace(
            regexp_replace(
                regexp_replace(original_text, prefix_pattern, ' ', 1, 0, 'i'),
                $$<!--([^-]|-[^-]|--[^>])*-->$$, ' '
            ),
            $$</?[[:alpha:]][^>]*>$$, ' '
        ) as plain_text,
        email_pattern,
        phone_pattern
    from source_narratives
    cross join patterns

),

normalized as (

    select
        *,
        regexp_replace(
            regexp_replace(
                regexp_replace(plain_text, $$(&#0*64;|&#x0*40;|&commat;)$$, '@', 1, 0, 'i'),
                $$(&#0*46;|&#x0*2e;|&period;)$$, '.', 1, 0, 'i'
            ),
            $$([[:space:]]|&nbsp;|&#0*160;|&#x0*a0;)+$$, ' ', 1, 0, 'i'
        ) as normalized_text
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
                regexp_replace(normalized_text, email_pattern, '[redacted]'),
                phone_pattern, '[redacted]', 1, 0, 'i'
            ),
            '[[:space:]]+', ' '
        )) as narrative_text,
        regexp_instr(original_text, email_pattern) > 0
            or regexp_instr(original_text, phone_pattern, 1, 1, 0, 'i') > 0
            or regexp_instr(normalized_text, email_pattern) > 0
            or regexp_instr(normalized_text, phone_pattern, 1, 1, 0, 'i') > 0 as was_redacted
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
