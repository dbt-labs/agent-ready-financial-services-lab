-- Return keys only so a failed test does not expose unredacted text.
select loan_id
from {{ ref('fct_loan_narratives') }}
where regexp_count(narrative_text, '[[:alnum:]_+.%!-]+@[[:alnum:]-]+([.][[:alnum:]-]+)+') > 0
    or regexp_count(narrative_text, '[+][0-9]([[:space:].()-]*[0-9]){6,14}') > 0
    or regexp_count(narrative_text, '([0-9]{3}|[(][0-9]{3}[)])[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4}') > 0
