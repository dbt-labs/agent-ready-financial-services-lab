-- Governance gate: flags declared public model columns whose names match a PII tag.
-- Enforced contracts on public models keep declared columns aligned with the relation.
{%- set pii_columns = [] -%}
{%- set violations = [] -%}

{%- if execute -%}
    {%- for node in graph.nodes.values() if node.resource_type == 'model' -%}
        {%- for col_name, col in node.columns.items() -%}
            {%- set legacy_meta = col.meta | default({}, true) -%}
            {%- set column_config = col.config | default({}, true) -%}
            {%- set config_meta = column_config.meta | default({}, true) -%}
            {%- if legacy_meta.get('contains_pii') or config_meta.get('contains_pii') -%}
                {%- do pii_columns.append(col_name | lower) -%}
            {%- endif -%}
        {%- endfor -%}
    {%- endfor -%}

    {%- for node in graph.nodes.values() if node.resource_type == 'model' -%}
        {%- if node.access | default(none) == 'public' or node.config.access | default(none) == 'public' -%}
            {%- for col_name in node.columns.keys() if (col_name | lower) in pii_columns -%}
                {%- do violations.append(node.name ~ '.' ~ col_name) -%}
            {%- endfor -%}
        {%- endif -%}
    {%- endfor -%}
{%- endif %}

{% if violations | length > 0 -%}
    {%- for violation in violations %}
select '{{ violation | replace("'", "''") }}' as pii_column_in_public_model
        {%- if not loop.last %} union all{% endif %}
    {%- endfor %}
{% else -%}
select 'none' as pii_column_in_public_model where 1 = 0
{%- endif %}
