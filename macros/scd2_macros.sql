{% macro open_end_date() %}'9999-12-31'::timestamp{% endmacro %}

{% macro scd2_columns(key_name='surrogate_key') %}
    dbt_scd_id                                    as {{ key_name }},
    dbt_valid_from                                as valid_from,
    coalesce(dbt_valid_to, {{ open_end_date() }}) as valid_to,
    (dbt_valid_to is null)                        as is_current
{% endmacro %}
{% macro clean_text_cols(cols) %}
    {%- for c in cols %}
    trim({{ c }}) as {{ c }}{% if not loop.last %},{% endif %}
    {%- endfor %}
{% endmacro %}

{% macro change_customer(customer_id, column, value) %}
    {% set raw_cols = {'segment': 'Segment', 'city': 'City', 'state': 'State', 'region': 'Region'} %}
    {% if column not in raw_cols %}
        {{ exceptions.raise_compiler_error("Colonne non suivie : " ~ column) }}
    {% endif %}
    {% set sql %}
        update {{ ref('raw_superstore') }}
        set "{{ raw_cols[column] }}" = '{{ value }}'
        where "Customer ID" = '{{ customer_id }}'
    {% endset %}
    {% do run_query(sql) %}
    {% do log("✅ " ~ customer_id ~ " : " ~ column ~ " -> " ~ value, info=True) %}
{% endmacro %}

{% macro show_history(customer_id) %}
    {% set sql %}
        select customer_id, segment, city, valid_from, valid_to, is_current
        from {{ ref('dim_customers') }}
        where customer_id = '{{ customer_id }}'
        order by valid_from
    {% endset %}
    {% do run_query(sql).print_table() %}
{% endmacro %}