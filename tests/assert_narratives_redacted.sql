{{ config(severity='error', store_failures=false) }}

-- Report only the key and match category; never return potentially sensitive text.
with inspected as (

    select
        loan_id,
        regexp_instr(narrative_text, $$[[:alnum:]_.%+!#$&'*+/=?^`{|}~-]+@[[:alnum:]-]+([.][[:alnum:]-]+)+$$) > 0 as has_email,
        regexp_instr(narrative_text, $$([+][0-9]([[:space:]().-]*[0-9]){7,14}|(1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}|[0-9]{3}[ .-][0-9]{4})$$) > 0 as has_phone
    from {{ ref('fct_loan_narratives') }}

)

select loan_id, has_email, has_phone
from inspected
where has_email or has_phone
