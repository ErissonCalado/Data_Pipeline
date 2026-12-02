-- ============================================
-- CAMADA GOLD: KPI - Performance de Produtos
-- ============================================
-- Conceito: Terceira camada da arquitetura Medalhão
-- Objetivo: Ranquear produtos por receita, volume e ticket médio

WITH metricas_produtos AS (
    SELECT
        id_produto AS produto_id,
        nome_produto,
        categoria,
        marca,
        preco_atual_produto,
        faixa_preco,
        SUM(receita_total) AS receita_total,
        SUM(quantidade) AS quantidade_total,
        COUNT(DISTINCT venda_id) AS total_vendas,
        AVG(receita_total) AS ticket_medio
    FROM {{ ref('silver_vendas_enriquecidas') }}
    GROUP BY 1, 2, 3, 4, 5, 6
)

SELECT
    *,
    ROW_NUMBER() OVER (ORDER BY receita_total DESC) AS ranking_receita,
    ROW_NUMBER() OVER (ORDER BY quantidade_total DESC) AS ranking_volume
FROM metricas_produtos
ORDER BY receita_total DESC
