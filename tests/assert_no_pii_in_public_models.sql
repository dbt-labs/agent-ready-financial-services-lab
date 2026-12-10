-- Governance gate: fails if a public model exposes a column name marked as personal data.
-- Reads the graph at compile time; enforced contracts keep public YAML columns aligned with SQL.
{%- set pii_columns = [] -%}
{%- set violations = [] -%}

{%- if execute -%}
  {%- for node in graph.nodes.values() if node.resource_type == 'model' -%}
    {%- for col_name, col in node.columns.items() if (col.meta.get('contains_pii') or (col.config is defined and col.config.meta is defined and col.config.meta.get('contains_pii'))) -%}
      {%- do pii_columns.append(col_name | lower) -%}
    {%- endfor -%}
  {%- endfor -%}

  {%- for node in graph.nodes.values() if node.resource_type == 'model' and (node.access == 'public' or node.config.access == 'public') -%}
    {%- for col_name in node.columns.keys() if (col_name | lower) in pii_columns -%}
      {%- do violations.append(node.name ~ '.' ~ col_name) -%}
    {%- endfor -%}
  {%- endfor -%}
{%- endif %}

{% if violations | length > 0 -%}
{%- for v in violations %}
select '{{ v | replace("'", "''") }}' as pii_column_in_public_model
{%- if not loop.last %} union all{% endif %}
{%- endfor %}
{%- else -%}
select 'none' as pii_column_in_public_model where 1 = 0
{%- endif %}
