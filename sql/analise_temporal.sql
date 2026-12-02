-- 1. Receita e volume por dia da semana (0 = Domingo, 6 = Sábado)
SELECT
    EXTRACT(DOW FROM data_venda::timestamp) AS dia_semana,
    ROUND(SUM(quantidade * preco_unitario)::numeric, 2) AS receita_total,
    SUM(quantidade) AS quantidade_total,
    COUNT(DISTINCT id_venda) AS total_vendas
FROM vendas
GROUP BY dia_semana
ORDER BY dia_semana;

-- 2. Distribuição de vendas por faixa horária
SELECT
    EXTRACT(HOUR FROM data_venda::timestamp) AS hora_venda,
    ROUND(SUM(quantidade * preco_unitario)::numeric, 2) AS receita_total,
    COUNT(DISTINCT id_venda) AS total_vendas
FROM vendas
GROUP BY hora_venda
ORDER BY hora_venda;

-- 3. Evolução da receita diária
SELECT
    DATE(data_venda::timestamp) AS data_venda,
    ROUND(SUM(quantidade * preco_unitario)::numeric, 2) AS receita_diaria,
    COUNT(DISTINCT id_venda) AS total_vendas
FROM vendas
GROUP BY DATE(data_venda::timestamp)
ORDER BY data_venda;

-- 4. Comparação de desempenho recente: últimos 7 dias vs últimos 30 dias (relativo à última venda)
WITH referencia AS (
    SELECT MAX(data_venda::timestamp) AS data_max
    FROM vendas
)
SELECT
    ROUND(
        SUM(
            CASE
                WHEN v.data_venda::timestamp >= r.data_max - INTERVAL '7 days'
                THEN v.quantidade * v.preco_unitario
                ELSE 0
            END
        )::numeric,
        2
    ) AS receita_7d,
    ROUND(
        SUM(
            CASE
                WHEN v.data_venda::timestamp >= r.data_max - INTERVAL '30 days'
                THEN v.quantidade * v.preco_unitario
                ELSE 0
            END
        )::numeric,
        2
    ) AS receita_30d
FROM vendas v
CROSS JOIN referencia r;
