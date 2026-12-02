WITH vendas_produtos AS (
    SELECT
        id_produto,
        SUM(quantidade) AS total_vendido
    FROM vendas
    GROUP BY id_produto
),
menor_preco_concorrencia AS (
    SELECT
        id_produto,
        MIN(preco_concorrente) AS menor_preco
    FROM preco_competidores
    GROUP BY id_produto
)
SELECT
    p.nome_produto,
    vp.total_vendido,
    p.preco_atual,
    mpc.menor_preco,
    ROUND(
        (
            ((p.preco_atual - mpc.menor_preco)
            / NULLIF(mpc.menor_preco, 0)) * 100
        )::numeric,
        2
    ) AS diferenca_percentual
FROM vendas_produtos vp
JOIN produtos p
    ON vp.id_produto = p.id_produto
JOIN menor_preco_concorrencia mpc
    ON vp.id_produto = mpc.id_produto
WHERE p.preco_atual > mpc.menor_preco
ORDER BY
    vp.total_vendido DESC,
    diferenca_percentual DESC;
