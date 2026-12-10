{{ config(group = 'lending', severity = 'error', store_failures = false) }}

-- Detect contact-shaped tokens, including spaced emails and additional phone
-- separators. Require recognizable grouping so separate amounts are not joined.
-- Return only a marker per failed row, never narrative text.
select 1 as contact_detected
from {{ ref('fct_loan_narratives') }}
where regexp_instr(
    narrative_redacted,
    $$[^[:space:]<>@]+[[:blank:]]*@[[:blank:]]*[[:alnum:]_-]+([.][[:alnum:]_-]+)*[[:blank:]]*[.][[:blank:]]*[[:alpha:]]{2}$$
) > 0
    or regexp_instr(
        narrative_redacted,
        $$[+][[:blank:]]*[0-9]([[:blank:].()–—-]*[0-9]){7}|\b[0-9]{10,}\b|\b[0-9]{3}[[:blank:]./–—-]+[0-9]{3}[[:blank:]./–—-]+[0-9]{4}\b|[(][0-9]{3}[)][[:blank:]./–—-]*[0-9]{3}[[:blank:]./–—-]*[0-9]{4}\b|\b([0-9]{3}[-.–—][0-9]{4}|[0-9]{5}[-–—][0-9]{5})\b$$
    ) > 0
