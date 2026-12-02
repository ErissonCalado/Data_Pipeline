{% macro calcular_variacao_percentual(valor_atual, valor_referencia) %}
    CASE
        WHEN {{ valor_referencia }} IS NOT NULL AND {{ valor_referencia }} > 0 THEN
            (({{ valor_atual }} - {{ valor_referencia }}) / NULLIF({{ valor_referencia }}, 0)) * 100
        ELSE NULL
    END
{% endmacro %}
