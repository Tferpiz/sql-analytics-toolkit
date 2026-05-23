-- ============================================================
-- ANÁLISE DE CLIENTES — RFM, CHURN, LTV, COHORT
-- ============================================================

-- 1. Segmentação RFM (Recency, Frequency, Monetary)
WITH rfm_base AS (
    SELECT
        customer_id,
        MAX(purchase_date)                    AS last_purchase_date,
        COUNT(*)                              AS frequency,
        SUM(amount)                           AS monetary,
        CURRENT_DATE - MAX(purchase_date)     AS recency_days
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency_days ASC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency DESC)    AS f_score,
        NTILE(5) OVER (ORDER BY monetary DESC)     AS m_score
    FROM rfm_base
)
SELECT
    customer_id,
    recency_days,
    frequency,
    ROUND(monetary, 2)  AS ltv,
    r_score, f_score, m_score,
    r_score + f_score + m_score AS rfm_total,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 THEN 'Campeão'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Fiel'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'Novo'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'Em risco'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Inativo'
        ELSE 'Potencial'
    END AS segment
FROM rfm_scores
ORDER BY rfm_total DESC;


-- 2. Cohort de retenção (% de clientes que voltaram mês a mês)
WITH first_purchase AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(purchase_date)) AS cohort_month
    FROM orders
    GROUP BY customer_id
),
cohort_activity AS (
    SELECT
        fp.customer_id,
        fp.cohort_month,
        DATE_TRUNC('month', o.purchase_date)    AS activity_month,
        EXTRACT(MONTH FROM AGE(
            DATE_TRUNC('month', o.purchase_date),
            fp.cohort_month
        ))                                      AS month_number
    FROM first_purchase fp
    JOIN orders o USING (customer_id)
)
SELECT
    cohort_month,
    month_number,
    COUNT(DISTINCT customer_id)                                     AS customers,
    ROUND(COUNT(DISTINCT customer_id) * 100.0 /
          FIRST_VALUE(COUNT(DISTINCT customer_id)) OVER (
              PARTITION BY cohort_month ORDER BY month_number
          ), 1)                                                     AS retention_rate_pct
FROM cohort_activity
GROUP BY 1, 2
ORDER BY 1, 2;


-- 3. Clientes em risco de churn (sem compra nos últimos 60 dias)
SELECT
    c.customer_id,
    c.name,
    c.email,
    MAX(o.purchase_date)                AS last_purchase,
    CURRENT_DATE - MAX(o.purchase_date) AS days_since_purchase,
    COUNT(o.id)                         AS total_orders,
    SUM(o.amount)                       AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id AND o.status = 'completed'
GROUP BY c.customer_id, c.name, c.email
HAVING CURRENT_DATE - MAX(o.purchase_date) BETWEEN 60 AND 180
ORDER BY days_since_purchase ASC;
