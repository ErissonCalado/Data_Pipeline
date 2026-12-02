SELECT
    p.nome_produto,
    ROUND(SUM(v.quantidade * v.preco_unitario)::numeric, 2) AS receita_total
FROM vendas v
JOIN produtos p
    ON v.id_produto = p.id_produto
GROUP BY p.nome_produto
ORDER BY receita_total DESC
LIMIT 10;
