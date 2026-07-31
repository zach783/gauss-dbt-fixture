-- Cross-database string functions for MySQL compatibility

{% macro ilike(column, pattern) %}
  {% if target.type == 'mysql' %}
    LOWER({{ column }}) LIKE LOWER({{ pattern }})
  {% elif target.type == 'bigquery' %}
    LOWER({{ column }}) LIKE LOWER({{ pattern }})
  {% else %}
    {{ column }} ilike {{ pattern }}
  {% endif %}
{% endmacro %}

{% macro concat_ws(separator, args) %}
  {% if target.type == 'mysql' %}
    CONCAT_WS({{ separator }}, {{ args|join(', ') }})
  {% else %}
    {{ args|join(" || '" ~ separator ~ "' || ") }}
  {% endif %}
{% endmacro %}