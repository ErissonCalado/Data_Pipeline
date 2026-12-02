-- ============================================
-- CAMADA GOLD: KPI - Resumo de Concorrentes
-- ============================================
-- Conceito: Terceira camada da arquitetura Medalhão
-- Objetivo: Avaliar posicionamento médio de cada empresa concorrente

SELECT
    pc.nome_concorrente,
    COUNT(DISTINCT pc.id_produto) AS produtos_monitorados,
    AVG(pc.preco_concorrente) AS preco_medio_concorrente,
    MIN(pc.preco_concorrente) AS menor_preco_observado,
    MAX(pc.preco_concorrente) AS maior_preco_observado,
    AVG(p.preco_atual) AS nosso_preco_medio_comparavel,
    {{ calcular_variacao_percentual('AVG(p.preco_atual)', 'AVG(pc.preco_concorrente)') }} AS diferenca_percentual_media
FROM {{ ref('silver_preco_competidores') }} pc
JOIN {{ ref('silver_produtos') }} p
    ON pc.id_produto = p.id_produto
WHERE pc.flag_preco_invalido = FALSE
  AND p.flag_preco_invalido = FALSE
GROUP BY pc.nome_concorrente
ORDER BY preco_medio_concorrente ASC
