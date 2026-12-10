{# Keep these patterns in sync with models/marts/fct_loan_narratives.sql. #}
{% set email_pattern %}[a-z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-z0-9]([a-z0-9-]*[a-z0-9])?([.][a-z0-9]([a-z0-9-]*[a-z0-9])?)+{% endset %}
{% set phone_pattern %}([+][0-9]([[:space:].()-]*[0-9]){7,14}|([+]?1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}|[0-9]{3}[[:space:].-]+[0-9]{4})([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]+)?{% endset %}

-- Return identifiers only so failure records do not repeat the detected contact details.
select loan_id
from {{ ref('fct_loan_narratives') }}
where regexp_instr(narrative_text, $${{ email_pattern }}|{{ phone_pattern }}$$, 1, 1, 0, 'i') > 0
