{% snapshot customers_snapshot %}

{{
    config(
      target_schema='snapshots',
      unique_key='customer_id',
      strategy='check',
      check_cols=['segment', 'city', 'state', 'region']
    )
}}

select * from {{ ref('customers_base') }}

{% endsnapshot %}
