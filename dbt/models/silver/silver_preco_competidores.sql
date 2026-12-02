{{
    config(
        materialized='table',
        schema='silver',
        tags=['silver', 'cleaned', 'precos', 'competidores']
    )
}}

-- ============================================
-- CAMADA SILVER: Preços de Concorrentes (Dados Limpos)
-- ============================================
-- Conceito: Segunda camada da arquitetura Medalhão
-- Objetivo: Limpar, padronizar, deduplicar e validar dados de concorrentes

WITH precos_deduplicados AS (
    SELECT
        id_produto,
        UPPER(TRIM(nome_concorrente)) AS nome_concorrente,
        preco_concorrente,
        data_coleta::timestamp AS data_coleta,
        DATE(data_coleta::timestamp) AS data_coleta_date,
        CASE
            WHEN preco_concorrente <= 0 THEN TRUE
            ELSE FALSE
        END AS flag_preco_invalido,
        ROW_NUMBER() OVER (
            PARTITION BY id_produto, UPPER(TRIM(nome_concorrente)), DATE(data_coleta::timestamp)
            ORDER BY data_coleta::timestamp DESC
        ) AS rn
    FROM {{ ref('bronze_preco_competidores') }}
    WHERE id_produto IS NOT NULL
      AND nome_concorrente IS NOT NULL
      AND data_coleta IS NOT NULL
)

SELECT
    id_produto,
    nome_concorrente,
    preco_concorrente,
    data_coleta,
    data_coleta_date,
    flag_preco_invalido
FROM precos_deduplicados
WHERE rn = 1
