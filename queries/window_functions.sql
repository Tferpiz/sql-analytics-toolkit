-- ============================================================
-- WINDOW FUNCTIONS — EXEMPLOS AVANÇADOS
-- ============================================================

-- 1. Running total (acumulado) de receita
SELECT
    purchase_date,
    amount,
    SUM(amount) OVER (ORDER BY purchase_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM orders
WHERE status = 'completed'
ORDER BY purchase_date;


-- 2. Ranking de clientes por receita dentro de cada mês
SELECT
    DATE_TRUNC('month', purchase_date)  AS month,
    customer_id,
    SUM(amount)                         AS monthly_revenue,
    RANK()     OVER (PARTITION BY DATE_TRUNC('month', purchase_date) ORDER BY SUM(amount) DESC) AS rank_in_month,
    DENSE_RANK() OVER (PARTITION BY DATE_TRUNC('month', purchase_date) ORDER BY SUM(amount) DESC) AS dense_rank
FROM orders
GROUP BY 1, 2
ORDER BY 1 DESC, rank_in_month;


-- 3. Variação entre o pedido atual e o anterior do mesmo cliente
SELECT
    customer_id,
    purchase_date,
    amount,
    LAG(amount)  OVER (PARTITION BY customer_id ORDER BY purchase_date) AS prev_order_amount,
    amount - LAG(amount) OVER (PARTITION BY customer_id ORDER BY purchase_date) AS delta,
    LEAD(purchase_date) OVER (PARTITION BY customer_id ORDER BY purchase_date) AS next_purchase_date
FROM orders
WHERE status = 'completed'
ORDER BY customer_id, purchase_date;


-- 4. Percentil de receita por pedido
SELECT
    order_id,
    customer_id,
    amount,
    PERCENT_RANK() OVER (ORDER BY amount)          AS percent_rank,
    NTILE(4)       OVER (ORDER BY amount)           AS quartile,
    CUME_DIST()    OVER (ORDER BY amount)           AS cumulative_dist
FROM orders
WHERE status = 'completed'
ORDER BY amount DESC;


-- 5. Média móvel de 3 meses
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', purchase_date) AS month,
        SUM(amount) AS revenue
    FROM orders
    WHERE status = 'completed'
    GROUP BY 1
)
SELECT
    month,
    revenue,
    ROUND(AVG(revenue) OVER (
        ORDER BY month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_3m
FROM monthly
ORDER BY month;
