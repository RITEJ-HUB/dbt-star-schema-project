{% macro open_end_date() %}'9999-12-31'::timestamp{% endmacro %}

{% macro scd2_columns(id_col='customer_id', key_name='customer_key') %}
    md5({{ id_col }} || '||' || dbt_valid_from::text) as {{ key_name }},
    case
        when row_number() over (partition by {{ id_col }} order by dbt_valid_from) = 1
        then date '1900-01-01'
        else dbt_valid_from::date
    end                                                  as valid_from,
    coalesce(dbt_valid_to, {{ open_end_date() }})::date  as valid_to,
    (dbt_valid_to is null)                               as is_current
{% endmacro %}
{% macro clean_text_cols(cols) %}
    {%- for c in cols %}
    trim({{ c }}) as {{ c }}{% if not loop.last %},{% endif %}
    {%- endfor %}
{% endmacro %}

{% macro change_customer(customer_id, new_segment) %}
    {% set sql %}
        update {{ ref('raw_superstore') }}
        set "Segment" = '{{ new_segment }}'
        where "Customer ID" = '{{ customer_id }}'
    {% endset %}
    {% do run_query(sql) %}
    {% do log("✅ " ~ customer_id ~ " : Segment -> " ~ new_segment, info=true) %}
{% endmacro %}

{% macro show_history(customer_id) %}
    {% set sql %}
        select customer_id, segment, valid_from, valid_to, is_current
        from {{ ref('dim_customer') }}
        where customer_id = '{{ customer_id }}'
        order by valid_from
    {% endset %}
    {% do run_query(sql).print_table() %}
{% endmacro %}