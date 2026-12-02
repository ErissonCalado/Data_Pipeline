SELECT
    c.id_cliente,
    c.nome_cliente,
    ROUND(SUM(v.quantidade * v.preco_unitario)::numeric, 2) AS receita_total
FROM vendas v
JOIN clientes c
    ON v.id_cliente = c.id_cliente
GROUP BY
    c.id_cliente,
    c.nome_cliente
ORDER BY receita_total DESC
LIMIT 10;
