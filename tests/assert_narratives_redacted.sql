{{ config(severity='error', store_failures=false) }}

select loan_id
from {{ ref('fct_loan_narratives') }}
where
    regexp_instr(narrative_text, '[[:alnum:]._%+-]+@[[:alnum:]-]+([.][[:alnum:]-]+)*[.][[:alpha:]]{2,}') > 0
    or regexp_instr(narrative_text, '([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}') > 0
    or regexp_instr(narrative_text, '[+]([0-9][[:blank:].()-]?){7,14}[0-9]') > 0
    or regexp_instr(narrative_text, '[0-9]{3}[ .-][0-9]{4}') > 0
