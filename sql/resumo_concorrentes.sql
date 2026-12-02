-- 1. Média, mínimo e máximo de preços por empresa concorrente
SELECT
    pc.nome_concorrente,
    COUNT(DISTINCT pc.id_produto) AS produtos_monitorados,
    ROUND(AVG(pc.preco_concorrente)::numeric, 2) AS preco_medio,
    ROUND(MIN(pc.preco_concorrente)::numeric, 2) AS menor_preco,
    ROUND(MAX(pc.preco_concorrente)::numeric, 2) AS maior_preco
FROM preco_competidores pc
GROUP BY pc.nome_concorrente
ORDER BY preco_medio ASC;

-- 2. Concorrente com maior preço praticado e dispersão por produto
SELECT
    p.id_produto,
    p.nome_produto,
    ROUND(MIN(pc.preco_concorrente)::numeric, 2) AS menor_preco_concorrente,
    ROUND(MAX(pc.preco_concorrente)::numeric, 2) AS maior_preco_concorrente,
    ROUND((MAX(pc.preco_concorrente) - MIN(pc.preco_concorrente))::numeric, 2) AS dispersao_preco,
    (
        ARRAY_AGG(pc.nome_concorrente ORDER BY pc.preco_concorrente DESC)
    )[1] AS concorrente_mais_caro
FROM preco_competidores pc
JOIN produtos p
    ON pc.id_produto = p.id_produto
GROUP BY
    p.id_produto,
    p.nome_produto
ORDER BY dispersao_preco DESC;
