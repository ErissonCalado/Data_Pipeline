SELECT
    p.nome_produto,
    p.preco_atual,
    ROUND(AVG(pc.preco_concorrente)::numeric, 2) AS preco_medio_concorrencia,
    ROUND(
        (
            ((p.preco_atual - AVG(pc.preco_concorrente))
            / NULLIF(AVG(pc.preco_concorrente), 0)) * 100
        )::numeric,
        2
    ) AS diferenca_percentual
FROM produtos p
JOIN preco_competidores pc
    ON p.id_produto = pc.id_produto
GROUP BY
    p.nome_produto,
    p.preco_atual
ORDER BY diferenca_percentual DESC;
