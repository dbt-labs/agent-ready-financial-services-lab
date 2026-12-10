-- Governance gate: fails if a public model exposes a column that staging tags as personal data.
-- It reads the project graph at compile time. Public models have enforced contracts, so the
-- columns declared in YAML are the columns the table really has.
{%- set pii_columns = [] -%}
{%- for node in graph.nodes.values() if node.resource_type == 'model' -%}
  {%- for col_name, col in node.columns.items() if (col.meta.get('contains_pii') or (col.config is defined and col.config.meta is defined and col.config.meta.get('contains_pii'))) -%}
    {%- do pii_columns.append(col_name | lower) -%}
  {%- endfor -%}
{%- endfor -%}

{%- set violations = [] -%}
{%- for node in graph.nodes.values() if node.resource_type == 'model' and (node.access == 'public' or node.config.access == 'public') -%}
  {%- for col_name in node.columns.keys() if (col_name | lower) in pii_columns -%}
    {%- do violations.append(node.name ~ '.' ~ col_name) -%}
  {%- endfor -%}
{%- endfor %}

{% if violations | length > 0 -%}
{%- for v in violations %}
select '{{ v }}' as pii_column_in_public_model
{%- if not loop.last %} union all{% endif %}
{%- endfor %}
{%- else -%}
select 'none' as pii_column_in_public_model where 1 = 0
{%- endif %}