{{
    config(
        materialized='table',
        schema='silver',
        tags=['silver', 'cleaned', 'produtos']
    )
}}

-- ============================================
-- CAMADA SILVER: Produtos (Dados Limpos)
-- ============================================
-- Conceito: Segunda camada da arquitetura Medalhão
-- Objetivo: Limpar, padronizar, deduplicar e enriquecer dados

WITH produtos_deduplicados AS (
    SELECT
        id_produto,
        UPPER(TRIM(nome_produto)) AS nome_produto,
        UPPER(TRIM(categoria)) AS categoria,
        UPPER(TRIM(marca)) AS marca,
        preco_atual,
        data_criacao::timestamp AS data_criacao,
        CASE
            WHEN preco_atual > 1000 THEN 'PREMIUM'
            WHEN preco_atual > 500 THEN 'MEDIO'
            ELSE 'BASICO'
        END AS faixa_preco,
        CASE
            WHEN preco_atual <= 0 THEN TRUE
            ELSE FALSE
        END AS flag_preco_invalido,
        ROW_NUMBER() OVER (
            PARTITION BY id_produto
            ORDER BY data_criacao::timestamp DESC
        ) AS rn
    FROM {{ ref('bronze_produtos') }}
    WHERE id_produto IS NOT NULL
      AND nome_produto IS NOT NULL
      AND categoria IS NOT NULL
)

SELECT
    id_produto,
    nome_produto,
    categoria,
    marca,
    preco_atual,
    data_criacao,
    faixa_preco,
    flag_preco_invalido
FROM produtos_deduplicados
WHERE rn = 1
