SELECT
    canal_venda,
    ROUND(SUM(quantidade * preco_unitario)::numeric, 2) AS receita_total,
    ROUND(
        (
            SUM(quantidade * preco_unitario)
            / NULLIF(SUM(SUM(quantidade * preco_unitario)) OVER (), 0)
            * 100
        )::numeric,
        2
    ) AS participacao_percentual
FROM vendas
GROUP BY canal_venda
ORDER BY receita_total DESC;
