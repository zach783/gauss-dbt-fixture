-- Cross-database date functions for MySQL compatibility

{% macro date_trunc(datepart, date_column) %}
  {% if target.type == 'mysql' %}
    {% if datepart == 'month' %}
      DATE_FORMAT({{ date_column }}, '%Y-%m-01')
    {% elif datepart == 'week' %}
      DATE_SUB({{ date_column }}, INTERVAL DAYOFWEEK({{ date_column }})-1 DAY)
    {% elif datepart == 'day' %}
      DATE({{ date_column }})
    {% elif datepart == 'year' %}
      DATE_FORMAT({{ date_column }}, '%Y-01-01')
    {% elif datepart == 'quarter' %}
      MAKEDATE(YEAR({{ date_column }}), 1) + INTERVAL QUARTER({{ date_column }}) QUARTER - INTERVAL 1 QUARTER
    {% else %}
      {{ date_column }}
    {% endif %}
  {% elif target.type == 'bigquery' %}
    date_trunc({{ date_column }}, {{ datepart }})
  {% else %}
    date_trunc('{{ datepart }}', {{ date_column }})
  {% endif %}
{% endmacro %}

{% macro datediff(datepart, start_date, end_date) %}
  {% if target.type == 'mysql' %}
    {% if datepart == 'day' %}
      DATEDIFF({{ end_date }}, {{ start_date }})
    {% elif datepart == 'week' %}
      FLOOR(DATEDIFF({{ end_date }}, {{ start_date }}) / 7)
    {% elif datepart == 'month' %}
      PERIOD_DIFF(DATE_FORMAT({{ end_date }}, '%Y%m'), DATE_FORMAT({{ start_date }}, '%Y%m'))
    {% elif datepart == 'year' %}
      YEAR({{ end_date }}) - YEAR({{ start_date }})
    {% else %}
      DATEDIFF({{ end_date }}, {{ start_date }})
    {% endif %}
  {% elif target.type == 'bigquery' %}
    date_diff(cast({{ end_date }} as date), cast({{ start_date }} as date), {{ datepart }})
  {% else %}
    datediff('{{ datepart }}', {{ start_date }}, {{ end_date }})
  {% endif %}
{% endmacro %}

{% macro dateadd(datepart, interval, from_date) %}
  {% if target.type == 'mysql' %}
    {% if datepart == 'day' %}
      DATE_ADD({{ from_date }}, INTERVAL {{ interval }} DAY)
    {% elif datepart == 'week' %}
      DATE_ADD({{ from_date }}, INTERVAL {{ interval }} WEEK)
    {% elif datepart == 'month' %}
      DATE_ADD({{ from_date }}, INTERVAL {{ interval }} MONTH)
    {% elif datepart == 'year' %}
      DATE_ADD({{ from_date }}, INTERVAL {{ interval }} YEAR)
    {% elif datepart == 'hour' %}
      DATE_ADD({{ from_date }}, INTERVAL {{ interval }} HOUR)
    {% else %}
      DATE_ADD({{ from_date }}, INTERVAL {{ interval }} {{ datepart }})
    {% endif %}
  {% elif target.type == 'bigquery' %}
    date_add(cast({{ from_date }} as date), interval {{ interval }} {{ datepart }})
  {% else %}
    dateadd('{{ datepart }}', {{ interval }}, {{ from_date }})
  {% endif %}
{% endmacro %}

{% macro current_timestamp_tz() %}
  {% if target.type == 'mysql' %}
    NOW()
  {% else %}
    current_timestamp
  {% endif %}
{% endmacro %}

{% macro current_date_tz() %}
  {% if target.type == 'mysql' %}
    CURDATE()
  {% else %}
    current_date
  {% endif %}
{% endmacro %}

{% macro extract_date_part(datepart, date_column) %}
  {% if target.type == 'mysql' %}
    {% if datepart == 'hour' %}
      HOUR({{ date_column }})
    {% elif datepart == 'dow' %}
      DAYOFWEEK({{ date_column }})
    {% elif datepart == 'day' %}
      DAY({{ date_column }})
    {% elif datepart == 'month' %}
      MONTH({{ date_column }})
    {% elif datepart == 'year' %}
      YEAR({{ date_column }})
    {% else %}
      EXTRACT({{ datepart }} FROM {{ date_column }})
    {% endif %}
  {% elif target.type == 'bigquery' %}
    {% if datepart == 'dow' %}
      extract(dayofweek from {{ date_column }})
    {% else %}
      extract({{ datepart }} from {{ date_column }})
    {% endif %}
  {% else %}
    extract({{ datepart }} from {{ date_column }})
  {% endif %}
{% endmacro %}