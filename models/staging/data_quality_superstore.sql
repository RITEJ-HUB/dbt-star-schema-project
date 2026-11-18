
{{ config(materialized='view') }}

SELECT
    COUNT(*) AS total_lignes,

    COUNT(*) FILTER (WHERE sales IS NULL)
        AS sales_nulles,

    COUNT(*) FILTER (WHERE quantity IS NULL)
        AS quantites_nulles,

    COUNT(*) FILTER (WHERE discount IS NULL)
        AS remises_nulles,

    COUNT(*) FILTER (WHERE profit IS NULL)
        AS profits_nuls,

    COUNT(*) FILTER (
        WHERE sales IS NULL
           OR quantity IS NULL
           OR discount IS NULL
           OR profit IS NULL
    ) AS lignes_incompletes

FROM {{ ref('stg_superstore') }}
