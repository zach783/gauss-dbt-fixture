-- Cross-database generate_series functionality for date spine generation

{% macro generate_date_spine(date_column, start_date, end_date) %}
  {% if target.type == 'mysql' %}
    -- MySQL 8.0+ recursive CTE approach
    with recursive date_spine as (
        select {{ start_date }} as date_day
        union all
        select DATE_ADD(date_day, INTERVAL 1 DAY)
        from date_spine
        where date_day < {{ end_date }}
    )
    select date_day as {{ date_column }}
    from date_spine
  {% else %}
    -- PostgreSQL/Snowflake approach
    select 
        dateadd(
            'day',
            row_number() over (order by null) - 1,
            {{ start_date }}
        ) as {{ date_column }}
    from table(generator(rowcount => datediff('day', {{ start_date }}, {{ end_date }}) + 1))
  {% endif %}
{% endmacro %}

{% macro generate_date_spine_from_table(table_name, date_column, group_by_columns=[]) %}
  {% if target.type == 'mysql' %}
    -- MySQL approach using recursive CTE
    with date_bounds as (
        select 
            {% if group_by_columns %}
                {% for col in group_by_columns %}
                    {{ col }},
                {% endfor %}
            {% endif %}
            min({{ date_column }}) as min_date,
            max({{ date_column }}) as max_date
        from {{ table_name }}
        {% if group_by_columns %}
            group by {{ group_by_columns|join(', ') }}
        {% endif %}
    ),
    recursive date_spine as (
        select 
            {% if group_by_columns %}
                {% for col in group_by_columns %}
                    {{ col }},
                {% endfor %}
            {% endif %}
            min_date as date_day,
            max_date
        from date_bounds
        
        union all
        
        select 
            {% if group_by_columns %}
                {% for col in group_by_columns %}
                    ds.{{ col }},
                {% endfor %}
            {% endif %}
            DATE_ADD(ds.date_day, INTERVAL 1 DAY) as date_day,
            ds.max_date
        from date_spine ds
        where ds.date_day < ds.max_date
    )
    select 
        {% if group_by_columns %}
            {% for col in group_by_columns %}
                {{ col }},
            {% endfor %}
        {% endif %}
        date_day
    from date_spine
  {% else %}
    -- PostgreSQL/Snowflake approach
    with date_bounds as (
        select 
            {% if group_by_columns %}
                {% for col in group_by_columns %}
                    {{ col }},
                {% endfor %}
            {% endif %}
            min({{ date_column }}) as min_date,
            max({{ date_column }}) as max_date
        from {{ table_name }}
        {% if group_by_columns %}
            group by {{ group_by_columns|join(', ') }}
        {% endif %}
    )
    select 
        {% if group_by_columns %}
            {% for col in group_by_columns %}
                db.{{ col }},
            {% endfor %}
        {% endif %}
        dateadd('day', gs.generated_number - 1, db.min_date) as date_day
    from date_bounds db
    cross join lateral generate_series(1, datediff('day', db.min_date, db.max_date) + 1) as gs(generated_number)
  {% endif %}
{% endmacro %}