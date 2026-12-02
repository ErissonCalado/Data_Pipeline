-- ============================================
-- CAMADA GOLD: KPI - Segmentação de Clientes
-- ============================================
-- Conceito: Terceira camada da arquitetura Medalhão
-- Objetivo: Criar segmentação de clientes baseada em receita

WITH receita_por_cliente AS (
    SELECT
        v.id_cliente,
        c.nome_cliente,
        c.estado,
        SUM(v.receita_total) AS receita_total,
        COUNT(DISTINCT v.id_venda) AS total_compras,
        AVG(v.receita_total) AS ticket_medio,
        MIN(v.data_venda_date) AS primeira_compra,
        MAX(v.data_venda_date) AS ultima_compra
    FROM {{ ref('silver_vendas') }} v
    LEFT JOIN {{ ref('silver_clientes') }} c
        ON v.id_cliente = c.id_cliente
    WHERE v.flag_quantidade_invalida = FALSE
      AND v.flag_preco_invalido = FALSE
    GROUP BY 1, 2, 3
)

SELECT
    id_cliente AS cliente_id,
    nome_cliente,
    estado,
    receita_total,
    total_compras,
    ticket_medio,
    primeira_compra,
    ultima_compra,
    {{ classificar_segmento_cliente('receita_total') }} AS segmento_cliente,
    ROW_NUMBER() OVER (ORDER BY receita_total DESC) AS ranking_receita
FROM receita_por_cliente
ORDER BY receita_total DESC
