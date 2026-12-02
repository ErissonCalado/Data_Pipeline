-- Garante que nenhum registro na tabela Gold de vendas temporais possua receita <= 0
SELECT
    data_venda,
    hora_venda,
    receita_total
FROM {{ ref('vendas_temporais') }}
WHERE receita_total <= 0
