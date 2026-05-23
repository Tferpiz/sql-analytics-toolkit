-- ============================================================
-- DATA QUALITY CHECKS — SQL
-- ============================================================

-- 1. Verificar nulos por coluna
SELECT
    'orders'           AS table_name,
    COUNT(*)           AS total_rows,
    SUM(CASE WHEN id            IS NULL THEN 1 ELSE 0 END) AS null_id,
    SUM(CASE WHEN customer_id   IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
    SUM(CASE WHEN purchase_date IS NULL THEN 1 ELSE 0 END) AS null_purchase_date,
    SUM(CASE WHEN amount        IS NULL THEN 1 ELSE 0 END) AS null_amount,
    SUM(CASE WHEN status        IS NULL THEN 1 ELSE 0 END) AS null_status
FROM orders;


-- 2. Verificar duplicatas por chave primária
SELECT
    id,
    COUNT(*) AS occurrences
FROM orders
GROUP BY id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;


-- 3. Valores fora do domínio permitido
SELECT
    id,
    status,
    'status inválido' AS issue
FROM orders
WHERE status NOT IN ('completed', 'pending', 'cancelled')

UNION ALL

SELECT
    id,
    CAST(amount AS VARCHAR),
    'amount negativo'
FROM orders
WHERE amount < 0

UNION ALL

SELECT
    id,
    CAST(purchase_date AS VARCHAR),
    'data no futuro'
FROM orders
WHERE purchase_date > CURRENT_DATE;


-- 4. Integridade referencial (orders sem customer)
SELECT
    o.id       AS order_id,
    o.customer_id
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 5. Resumo geral de qualidade
WITH checks AS (
    SELECT
        COUNT(*)                                                    AS total,
        SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END)                AS null_pk,
        SUM(CASE WHEN amount < 0 THEN 1 ELSE 0 END)                AS negative_amount,
        SUM(CASE WHEN status NOT IN ('completed','pending','cancelled') THEN 1 ELSE 0 END) AS invalid_status
    FROM orders
)
SELECT
    total                                                           AS total_rows,
    null_pk                                                         AS pk_violations,
    negative_amount                                                 AS amount_violations,
    invalid_status                                                  AS status_violations,
    ROUND((total - null_pk - negative_amount - invalid_status)::NUMERIC / total * 100, 2) AS quality_score_pct
FROM checks;
