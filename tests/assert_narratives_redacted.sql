with matches as (

    select
        loan_id,
        regexp_instr(narrative_text, '[[:alnum:]_.%+!-]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}') > 0 as has_email,
        regexp_instr(narrative_text, '([+]?[0-9]{1,3}[[:space:].-]*)?([(][0-9]{2,4}[)]|[0-9]{2,4})[[:space:].-]*[0-9]{3,4}[[:space:].-]*[0-9]{4}|[0-9]{3}[-. ][0-9]{4}') > 0 as has_phone
    from {{ ref('fct_loan_narratives') }}

)

select loan_id, has_email, has_phone
from matches
where has_email or has_phone
