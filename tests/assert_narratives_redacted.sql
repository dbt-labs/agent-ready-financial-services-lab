{% set email_pattern = "[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+([.][A-Za-z0-9-]+)*[.][A-Za-z]{2,}" %}
{% set phone_pattern = '[+][0-9]([[:space:].()-]*[0-9]){6,14}|([+]?1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}|[0-9]{3}[.-][0-9]{4}' %}

select loan_id
from {{ ref('fct_loan_narratives') }}
where regexp_instr(narrative_text, $${{ email_pattern }}$$) > 0
    or regexp_instr(narrative_text, $${{ phone_pattern }}$$) > 0
