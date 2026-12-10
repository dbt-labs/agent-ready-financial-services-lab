{{ config(severity='error') }}

{# Compare declared public columns with staging PII tags by name, not lineage. #}
{% set pii_columns = [] %}
{% set violations = [] %}

{% if execute %}
    {% for node in graph.nodes.values() if node.resource_type == 'model' and node.original_file_path[:15] == 'models/staging/' %}
        {% for col_name, col in node.columns.items() %}
            {% set legacy_meta = col.meta | default({}, true) %}
            {% set column_config = col.config | default({}, true) %}
            {% set config_meta = column_config.meta | default({}, true) %}
            {% if legacy_meta.get('contains_pii') == true or config_meta.get('contains_pii') == true %}
                {% do pii_columns.append(col_name | lower) %}
            {% endif %}
        {% endfor %}
    {% endfor %}

    {% for node in graph.nodes.values() if node.resource_type == 'model' %}
        {% if (node.access | default(none)) == 'public' or (node.config.access | default(none)) == 'public' %}
            {% for col_name in node.columns.keys() if (col_name | lower) in pii_columns %}
                {% do violations.append(node.name ~ '.' ~ col_name) %}
            {% endfor %}
        {% endif %}
    {% endfor %}
{% endif %}

{% for violation in violations | sort %}
select '{{ violation | replace("'", "''") }}' as pii_column_in_public_model
{% if not loop.last %}union all{% endif %}
{% else %}
select cast(null as varchar) as pii_column_in_public_model where 1 = 0
{% endfor %}
