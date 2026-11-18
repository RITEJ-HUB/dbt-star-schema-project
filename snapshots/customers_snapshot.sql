{% snapshot customers_snapshot %}

{{
    config(
        target_schema='snapshots',
        unique_key='customer_id',
        strategy='check',
        check_cols=['segment', 'city', 'state', 'region']
    )
}}

SELECT *
FROM {{ ref('customers_base') }}

{% endsnapshot %}