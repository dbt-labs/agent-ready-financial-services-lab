-- Return identifiers only: a failed test must not reproduce sensitive text.
select loan_id
from {{ ref('fct_loan_narratives') }}
where regexp_instr(narrative_text, $$[^[:space:]<>@]+@[[:alnum:]-]+([.][[:alnum:]-]+)+$$) > 0
    or regexp_instr(narrative_text, $$[0-9]{10}|([(][0-9]{3}[)]|[0-9]{3})[ .-]*[0-9]{3}[ .-]*[0-9]{4}$$) > 0
    or regexp_instr(narrative_text, $$[+][0-9]{1,3}([ .()-]*[0-9]){7,14}|[0-9]{3}[ .-][0-9]{4}$$) > 0
