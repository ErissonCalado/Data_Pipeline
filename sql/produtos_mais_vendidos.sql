SELECT
    p.id_produto,
    p.nome_produto,
    SUM(v.quantidade) AS total_vendido
FROM vendas v
JOIN produtos p
    ON v.id_produto = p.id_produto
GROUP BY
    p.id_produto,
    p.nome_produto
ORDER BY total_vendido DESC
LIMIT 10;
