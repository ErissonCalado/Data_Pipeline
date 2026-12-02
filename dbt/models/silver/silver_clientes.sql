{{
    config(
        materialized='table',
        schema='silver',
        tags=['silver', 'cleaned', 'clientes']
    )
}}

-- ============================================
-- CAMADA SILVER: Clientes (Dados Limpos)
-- ============================================
-- Conceito: Segunda camada da arquitetura Medalhão
-- Objetivo: Limpar, padronizar, deduplicar e enriquecer dados

WITH clientes_deduplicados AS (
    SELECT
        id_cliente,
        UPPER(TRIM(nome_cliente)) AS nome_cliente,
        UPPER(TRIM(estado)) AS estado,
        UPPER(TRIM(pais)) AS pais,
        data_cadastro::timestamp AS data_cadastro,
        ROW_NUMBER() OVER (
            PARTITION BY id_cliente
            ORDER BY data_cadastro::timestamp DESC
        ) AS rn
    FROM {{ ref('bronze_clientes') }}
    WHERE id_cliente IS NOT NULL
      AND nome_cliente IS NOT NULL
)

SELECT
    id_cliente,
    nome_cliente,
    estado,
    pais,
    data_cadastro
FROM clientes_deduplicados
WHERE rn = 1
