{% set email_pattern = "[[:alnum:]_.%+!#$&'*/=?^{}|~-]+@[[:alnum:]-]+([.][[:alnum:]-]+)+" %}
{% set phone_pattern = '([+][[:space:]]*)?[(]?[0-9]([[:space:].()–—-]*[0-9]){6,14}([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]{1,6})?' %}

-- Return only identifiers so suspected contact data isn't surfaced in test results.
select loan_id
from {{ ref('fct_loan_narratives') }}
where regexp_instr(narrative_text, $${{ email_pattern }}$$) > 0
    or regexp_instr(narrative_text, $${{ phone_pattern }}$$, 1, 1, 0, 'i') > 0
