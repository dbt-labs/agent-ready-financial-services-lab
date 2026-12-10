-- Return identifiers only so failing output does not copy sensitive text.
select loan_id
from {{ ref('fct_loan_narratives') }}
where regexp_instr(narrative_text, {{ loan_narrative_email_pattern() }}, 1, 1, 0, 'i') > 0
    or regexp_instr(narrative_text, {{ loan_narrative_phone_pattern() }}, 1, 1, 0, 'i') > 0