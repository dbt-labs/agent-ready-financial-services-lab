{% macro loan_narrative_email_pattern() -%}
    $$[-a-z0-9.!#$%&'*+/=?^_`{|}~]+@([a-z0-9-]+[.])+[a-z]{2,}$$
{%- endmacro %}

{% macro loan_narrative_phone_pattern() -%}
    '([+][1-9][0-9]{0,2}([[:space:].-]*[(]?[0-9]{1,4}[)]?){2,5}|([+]?1[[:space:].-]*)?([(][0-9]{3}[)]|[0-9]{3})[[:space:].-]*[0-9]{3}[[:space:].-]*[0-9]{4})([[:space:]]*(ext[.]?|x|#)[[:space:]]*[0-9]{1,6})?'
{%- endmacro %}