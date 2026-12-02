-- Garante consistência entre a receita do cliente e o segmento atribuído
SELECT
    cliente_id,
    receita_total,
    segmento_cliente
FROM {{ ref('clientes_segmentacao') }}
WHERE (receita_total >= {{ var('segmentacao_vip_threshold', 10000) }} AND segmento_cliente <> 'VIP')
   OR (receita_total >= {{ var('segmentacao_top_tier_threshold', 5000) }}
       AND receita_total < {{ var('segmentacao_vip_threshold', 10000) }}
       AND segmento_cliente <> 'TOP_TIER')
   OR (receita_total < {{ var('segmentacao_top_tier_threshold', 5000) }} AND segmento_cliente <> 'REGULAR')
