-- ============================================
-- CAMADA GOLD: KPI - Receita por Categoria, Marca e Canal
-- ============================================
-- Conceito: Terceira camada da arquitetura Medalhão
-- Objetivo: Consolidar receita, volume e ticket médio por dimensões comerciais

SELECT
    categoria,
    marca,
    canal_venda,
    SUM(receita_total) AS receita_total,
    SUM(quantidade) AS quantidade_total,
    COUNT(DISTINCT venda_id) AS total_vendas,
    COUNT(DISTINCT id_cliente) AS total_clientes_unicos,
    AVG(receita_total) AS ticket_medio
FROM {{ ref('silver_vendas_enriquecidas') }}
GROUP BY 1, 2, 3
ORDER BY receita_total DESC
