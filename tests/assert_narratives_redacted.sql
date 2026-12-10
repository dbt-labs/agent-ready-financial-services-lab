{{ config(store_failures=false) }}

with narratives as (

    select loan_id, narrative_text
    from {{ ref('fct_loan_narratives') }}

)

-- Independently look for an email-like token or a phone-like digit run.
-- Return IDs and categories only; do not surface the matched text.
select loan_id, 'email' as finding_type
from narratives
where regexp_instr(narrative_text, '[^[:space:]<>@]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}') > 0

union all

select loan_id, 'phone' as finding_type
from narratives
where regexp_instr(
    narrative_text,
    '(^|[^[:alnum:]$])([+]([0-9][ .()-]*){9,14}[0-9]|([(][0-9]{3}[)]|[0-9]{3})[ .-]*[0-9]{3}[ .-]*[0-9]{4})($|[^[:alnum:]])'
) > 0
