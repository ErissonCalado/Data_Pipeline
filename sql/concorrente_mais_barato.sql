WITH ranking_precos AS (
    SELECT
        p.nome_produto,
        pc.nome_concorrente,
        pc.preco_concorrente,
        ROW_NUMBER() OVER (
            PARTITION BY p.id_produto
            ORDER BY pc.preco_concorrente ASC
        ) AS ranking
    FROM preco_competidores pc
    JOIN produtos p
        ON pc.id_produto = p.id_produto
)
SELECT
    nome_produto,
    nome_concorrente,
    preco_concorrente,
    ranking
FROM ranking_precos
WHERE ranking = 1;
