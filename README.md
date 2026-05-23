# SQL Analytics Toolkit

Biblioteca de queries SQL avançadas para **analytics**, **data warehouse** e **KPIs de negócio**. Compatível com PostgreSQL, Redshift, BigQuery e SQL Server. Pronto para copiar, adaptar e usar em produção.

## Categorias

| Categoria | Descrição |
|---|---|
| [KPIs de Vendas](queries/sales_kpis.sql) | Receita, ticket médio, taxa de conversão |
| [Análise de Clientes](queries/customer_analysis.sql) | RFM, churn, LTV, cohort |
| [Window Functions](queries/window_functions.sql) | Running totals, rank, lag/lead |
| [Data Quality](queries/data_quality.sql) | Checks de nulos, duplicatas, integridade |
| [Otimização](queries/performance.sql) | Índices, particionamento, explain |

## Exemplos rápidos

### Receita por mês com crescimento MoM
```sql
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', purchase_date) AS month,
        SUM(amount)                         AS revenue
    FROM orders
    WHERE status = 'completed'
    GROUP BY 1
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)                          AS prev_month,
    ROUND((revenue / LAG(revenue) OVER (ORDER BY month) - 1) * 100, 1) AS mom_growth_pct
FROM monthly
ORDER BY month;
```

### Segmentação RFM de clientes
```sql
WITH rfm AS (
    SELECT
        customer_id,
        MAX(purchase_date)                        AS last_purchase,
        COUNT(*)                                  AS frequency,
        SUM(amount)                               AS monetary,
        CURRENT_DATE - MAX(purchase_date)         AS recency_days
    FROM orders
    GROUP BY customer_id
)
SELECT
    customer_id,
    CASE
        WHEN recency_days <= 30  THEN 'Ativo'
        WHEN recency_days <= 90  THEN 'Em risco'
        ELSE 'Inativo'
    END AS segment,
    frequency,
    ROUND(monetary, 2) AS ltv
FROM rfm
ORDER BY monetary DESC;
```

## Como usar

1. Clone o repositório
2. Escolha o arquivo da categoria desejada em `queries/`
3. Substitua os nomes de tabelas pelo seu schema
4. Execute direto no seu data warehouse

## Compatibilidade

| Banco | Status |
|---|---|
| PostgreSQL | ✅ Compatível |
| Amazon Redshift | ✅ Compatível |
| BigQuery | ✅ Compatível (pequenas adaptações) |
| SQL Server | ✅ Compatível |
| MySQL | ⚠️ Adaptações necessárias |

## Licença

MIT
