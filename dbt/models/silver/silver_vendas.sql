{{
    config(
        materialized='table',
        schema='silver',
        tags=['silver', 'cleaned', 'vendas']
    )
}}

-- ============================================
-- CAMADA SILVER: Vendas (Dados Limpos e Enriquecidos)
-- ============================================
-- Conceito: Segunda camada da arquitetura Medalhão
-- Objetivo: Limpar, padronizar, deduplicar e enriquecer dados

WITH vendas_deduplicadas AS (
    SELECT
        v.id_venda,
        v.id_cliente,
        v.id_produto,
        v.quantidade,
        v.preco_unitario,
        v.data_venda::timestamp AS data_venda,
        UPPER(TRIM(v.canal_venda)) AS canal_venda,
        v.quantidade * v.preco_unitario AS receita_total,
        DATE(v.data_venda::timestamp) AS data_venda_date,
        EXTRACT(YEAR FROM v.data_venda::timestamp) AS ano_venda,
        EXTRACT(MONTH FROM v.data_venda::timestamp) AS mes_venda,
        EXTRACT(DAY FROM v.data_venda::timestamp) AS dia_venda,
        EXTRACT(DOW FROM v.data_venda::timestamp) AS dia_semana,
        EXTRACT(HOUR FROM v.data_venda::timestamp) AS hora_venda,
        CASE
            WHEN v.quantidade <= 0 THEN TRUE
            ELSE FALSE
        END AS flag_quantidade_invalida,
        CASE
            WHEN v.preco_unitario <= 0 THEN TRUE
            ELSE FALSE
        END AS flag_preco_invalido,
        ROW_NUMBER() OVER (
            PARTITION BY v.id_venda
            ORDER BY v.data_venda::timestamp DESC
        ) AS rn
    FROM {{ ref('bronze_vendas') }} v
    WHERE v.id_venda IS NOT NULL
      AND v.id_cliente IS NOT NULL
      AND v.id_produto IS NOT NULL
      AND v.data_venda IS NOT NULL
)

SELECT
    id_venda,
    id_cliente,
    id_produto,
    quantidade,
    preco_unitario,
    data_venda,
    canal_venda,
    receita_total,
    data_venda_date,
    ano_venda,
    mes_venda,
    dia_venda,
    dia_semana,
    hora_venda,
    flag_quantidade_invalida,
    flag_preco_invalido
FROM vendas_deduplicadas
WHERE rn = 1
