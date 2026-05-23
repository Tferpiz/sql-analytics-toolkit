-- ============================================================
-- KPIs DE VENDAS
-- Compatível com: PostgreSQL, Redshift, BigQuery, SQL Server
-- ============================================================

-- 1. Receita total por período
SELECT
    DATE_TRUNC('month', purchase_date) AS period,
    COUNT(*)                           AS total_orders,
    COUNT(DISTINCT customer_id)        AS unique_customers,
    SUM(amount)                        AS total_revenue,
    ROUND(AVG(amount), 2)              AS avg_order_value,
    SUM(CASE WHEN status = 'completed' THEN amount ELSE 0 END) AS completed_revenue
FROM orders
WHERE purchase_date >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY 1
ORDER BY 1 DESC;


-- 2. Crescimento de receita MoM (Month over Month)
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', purchase_date) AS month,
        SUM(amount)                        AS revenue
    FROM orders
    WHERE status = 'completed'
    GROUP BY 1
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)                                      AS prev_month_revenue,
    ROUND((revenue / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) - 1) * 100, 1) AS mom_growth_pct
FROM monthly_revenue
ORDER BY month DESC;


-- 3. Taxa de conversão e cancelamento
SELECT
    DATE_TRUNC('month', purchase_date)                          AS month,
    COUNT(*)                                                    AS total_orders,
    SUM(CASE WHEN status = 'completed'  THEN 1 ELSE 0 END)     AS completed,
    SUM(CASE WHEN status = 'cancelled'  THEN 1 ELSE 0 END)     AS cancelled,
    ROUND(SUM(CASE WHEN status = 'completed' THEN 1.0 ELSE 0 END) / COUNT(*) * 100, 1) AS completion_rate_pct,
    ROUND(SUM(CASE WHEN status = 'cancelled' THEN 1.0 ELSE 0 END) / COUNT(*) * 100, 1) AS cancellation_rate_pct
FROM orders
GROUP BY 1
ORDER BY 1 DESC;


-- 4. Top 10 produtos por receita
SELECT
    product_id,
    product_name,
    COUNT(*)          AS units_sold,
    SUM(amount)       AS total_revenue,
    ROUND(AVG(amount), 2) AS avg_price,
    ROUND(SUM(amount) / SUM(SUM(amount)) OVER () * 100, 1) AS revenue_share_pct
FROM order_items oi
JOIN products p USING (product_id)
WHERE status = 'completed'
GROUP BY 1, 2
ORDER BY total_revenue DESC
LIMIT 10;


-- 5. Receita acumulada no ano (YTD)
SELECT
    DATE_TRUNC('month', purchase_date)          AS month,
    SUM(amount)                                  AS monthly_revenue,
    SUM(SUM(amount)) OVER (
        PARTITION BY DATE_TRUNC('year', purchase_date)
        ORDER BY DATE_TRUNC('month', purchase_date)
    )                                            AS ytd_revenue
FROM orders
WHERE status = 'completed'
  AND EXTRACT(YEAR FROM purchase_date) = EXTRACT(YEAR FROM CURRENT_DATE)
GROUP BY 1
ORDER BY 1;
