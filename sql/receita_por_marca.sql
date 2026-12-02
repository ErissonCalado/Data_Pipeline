SELECT
    p.marca,
    ROUND(SUM(v.quantidade * v.preco_unitario)::numeric, 2) AS receita_total,
    SUM(v.quantidade) AS quantidade_vendida,
    COUNT(DISTINCT v.id_venda) AS total_vendas
FROM vendas v
JOIN produtos p
    ON v.id_produto = p.id_produto
GROUP BY p.marca
ORDER BY receita_total DESC;
