
SELECT
    f.discount,
    COUNT(*) AS order_lines,
    ROUND(SUM(f.sales)::numeric, 2) AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    ROUND(
        (100.0 * SUM(f.profit) / NULLIF(SUM(f.sales), 0))::numeric,
        1
    ) AS profit_margin_pct
FROM {{ ref('fct_sales') }} f
GROUP BY f.discount
ORDER BY f.discount;
