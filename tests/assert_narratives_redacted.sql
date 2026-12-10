-- Fails if any public narrative still contains an email address or phone number.
-- Snowflake's regexp_like matches the whole string, so each pattern is wrapped in .* to
-- find it anywhere in the text; 's' lets . match newlines as a safety net.
-- Returns no rows when everything is clean.

select *
from {{ ref('fct_loan_narratives') }}
where regexp_like(narrative_text, '.*[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}.*', 's')
   or regexp_like(narrative_text, '.*[(]?[0-9]{3}[)]?[ .-]?[0-9]{3}[ .-]?[0-9]{4}.*', 's')
