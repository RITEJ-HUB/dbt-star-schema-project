{% macro update_city_demo() %}
    {% set sql %}
        UPDATE dbt_dev.raw_superstore
        SET "Segment" = 'Corporate'
        WHERE "Customer ID" = 'AA-10315';
    {% endset %}
    {% do run_query(sql) %}
    {% do log("✅ Segment mis à jour en Corporate.", info=True) %}
{% endmacro %}

{% macro check_demo() %}
    {% set sql %}
        SELECT customer_id, customer_name, segment, dbt_valid_from, dbt_valid_to 
        FROM snapshots.customers_snapshot 
        WHERE customer_id = 'AA-10315';
    {% endset %}
    {% set results = run_query(sql) %}
    {% do results.print_table() %}
{% endmacro %}

{% macro reset_demo() %}
    {% set sql %}
        UPDATE dbt_dev.raw_superstore
        SET "Segment" = 'Consumer'
        WHERE "Customer ID" = 'AA-10315';
    {% endset %}
    {% do run_query(sql) %}
    {% do log("✅ Segment réinitialisé à Consumer.", info=True) %}
{% endmacro %}

{% macro drop_snapshot() %}
    {% set sql %}
        DROP TABLE IF EXISTS snapshots.customers_snapshot CASCADE;
    {% endset %}
    {% do run_query(sql) %}
    {% do log("🗑️ Table snapshot supprimée.", info=True) %}
{% endmacro %}