{{ config(severity='error', store_failures=false) }}

{% set email_pattern = "[[:alnum:]_.%+'-]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}" %}
{% set phone_pattern = '[+][0-9]{1,3}[[:space:].-]*([(][0-9]{1,5}[)]|[0-9])([[:space:].-]*[0-9]){6,12}|([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}' %}

-- Return identifiers only so failing results never reproduce contact details.
select loan_id
from {{ ref('fct_loan_narratives') }}
where regexp_instr(narrative_text, $${{ email_pattern }}$$, 1, 1, 0, 'i') > 0
    or regexp_instr(narrative_text, $${{ phone_pattern }}$$, 1, 1, 0, 'i') > 0
