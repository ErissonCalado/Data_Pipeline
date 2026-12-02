SELECT
    p.id_produto,
    p.nome_produto,
    p.categoria,
    COUNT(DISTINCT v.id_venda) AS total_vendas,
    ROUND(AVG(v.quantidade * v.preco_unitario)::numeric, 2) AS valor_medio_venda,
    ROUND(SUM(v.quantidade * v.preco_unitario)::numeric, 2) AS receita_total
FROM vendas v
JOIN produtos p
    ON v.id_produto = p.id_produto
GROUP BY
    p.id_produto,
    p.nome_produto,
    p.categoria
ORDER BY valor_medio_venda DESC
LIMIT 10;
