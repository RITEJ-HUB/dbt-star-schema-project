{% snapshot customers_snapshot %}

{{
    config(
      target_schema='snapshots',
      unique_key='customer_id',
      strategy='check',
      check_cols=['city']
    )
}}

select * from {{ ref('customers_base') }}

{% endsnapshot %}
