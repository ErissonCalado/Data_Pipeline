{% macro classificar_segmento_cliente(receita_col) %}
    CASE
        WHEN {{ receita_col }} >= {{ var('segmentacao_vip_threshold', 10000) }} THEN 'VIP'
        WHEN {{ receita_col }} >= {{ var('segmentacao_top_tier_threshold', 5000) }} THEN 'TOP_TIER'
        ELSE 'REGULAR'
    END
{% endmacro %}
