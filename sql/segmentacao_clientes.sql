-- 1. Classificação individual dos clientes (alinhada aos limiares do dbt: VIP >= 10.000, TOP_TIER >= 5.000)
WITH receita_clientes AS (
    SELECT
        c.id_cliente,
        c.nome_cliente,
        COUNT(DISTINCT v.id_venda) AS total_compras,
        SUM(v.quantidade * v.preco_unitario) AS receita_total,
        AVG(v.quantidade * v.preco_unitario) AS ticket_medio
    FROM vendas v
    JOIN clientes c
        ON v.id_cliente = c.id_cliente
    GROUP BY
        c.id_cliente,
        c.nome_cliente
)
SELECT
    id_cliente,
    nome_cliente,
    total_compras,
    ROUND(receita_total::numeric, 2) AS receita_total,
    ROUND(ticket_medio::numeric, 2) AS ticket_medio,
    CASE
        WHEN receita_total >= 10000 THEN 'VIP'
        WHEN receita_total >= 5000 THEN 'TOP_TIER'
        ELSE 'REGULAR'
    END AS segmento
FROM receita_clientes
ORDER BY receita_total DESC;

-- 2. Resumo por segmento: distribuição percentual, ticket médio e frequência média
WITH clientes_segmentados AS (
    SELECT
        c.id_cliente,
        COUNT(DISTINCT v.id_venda) AS total_compras,
        SUM(v.quantidade * v.preco_unitario) AS receita_total,
        CASE
            WHEN SUM(v.quantidade * v.preco_unitario) >= 10000 THEN 'VIP'
            WHEN SUM(v.quantidade * v.preco_unitario) >= 5000 THEN 'TOP_TIER'
            ELSE 'REGULAR'
        END AS segmento
    FROM vendas v
    JOIN clientes c
        ON v.id_cliente = c.id_cliente
    GROUP BY c.id_cliente
)
SELECT
    segmento,
    COUNT(*) AS total_clientes,
    ROUND((COUNT(*)::numeric / NULLIF(SUM(COUNT(*)) OVER (), 0)) * 100, 2) AS percentual_clientes,
    ROUND(AVG(receita_total)::numeric, 2) AS receita_media_cliente,
    ROUND(AVG(total_compras)::numeric, 2) AS frequencia_media_compras
FROM clientes_segmentados
GROUP BY segmento
ORDER BY receita_media_cliente DESC;
