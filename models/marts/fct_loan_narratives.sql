{{ config(materialized='table') }}

{% set email_pattern = '[[:alnum:].!#$%&*+/=?^_`{|}~+-]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}' %}
{% set phone_pattern = '([+]([0-9][[:blank:].()-]?){7,14}[0-9]|([+]?[1][[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}|[0-9]{3}[ .-][0-9]{4})([[:blank:]]*(ext[.]?|x|#)[[:blank:]]*[0-9]{1,6})?' %}

with loans as (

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

without_prefixes as (

    select
        *,
        regexp_replace(
            original_text,
            'Borrower[[:space:]]+added[[:space:]]+on[[:space:]]+[0-9]{2}/[0-9]{2}/[0-9]{2}[[:space:]]*(>|&gt;)[[:space:]]*',
            '', 1, 0, 'i'
        ) as unprefixed_text
    from loans

),

without_markup as (

    select
        *,
        regexp_replace(
            regexp_replace(
                regexp_replace(
                    unprefixed_text,
                    '</?(br|p|div|li|tr)([[:space:]][^>]*)?/?[[:space:]]*>|&nbsp;|&#160;',
                    ' ', 1, 0, 'i'
                ),
                '<[^>]+>', ''
            ),
            '[[:space:]]+', ' '
        ) as plain_text
    from without_prefixes

),

redacted as (

    select
        *,
        regexp_replace(
            regexp_replace(plain_text, '{{ email_pattern }}', '[redacted]'),
            '{{ phone_pattern }}', '[redacted]', 1, 0, 'i'
        ) as redacted_text
    from without_markup

),

final as (

    select
        loan_id,
        grade_name,
        loan_status,
        purpose,
        issue_month,
        trim(regexp_replace(redacted_text, '[[:space:]]+', ' ')) as narrative_text,
        (
            plain_text <> redacted_text
            or regexp_instr(original_text, '{{ email_pattern }}') > 0
            or regexp_instr(original_text, '{{ phone_pattern }}', 1, 1, 0, 'i') > 0
        ) as was_redacted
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
from final
where narrative_text <> ''
