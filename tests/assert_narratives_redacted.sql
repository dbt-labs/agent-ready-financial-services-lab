-- Report only the affected loan IDs; do not expose the matching narrative text.
select loan_id
from {{ ref('fct_loan_narratives') }}
where regexp_instr(narrative_text, $$[^[:space:]<>@]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}$$) > 0
    or regexp_instr(narrative_text, $$([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}$$) > 0
    or regexp_instr(narrative_text, $$[+][1-9]([(]?[[:space:].-]*[0-9][)]?){6,14}$$) > 0
