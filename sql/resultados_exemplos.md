# Exemplos de Resultados das Consultas SQL

Este documento reúne exemplos de saída obtidos a partir das consultas da pasta `sql/` sobre os dados carregados no PostgreSQL.

## `analise_temporal.sql` (Receita por dia da semana)

| dia_semana | receita   |
| ---------- | --------- |
| 0          | 160225.98 |
| 1          | 135781.20 |
| 2          | 128129.19 |
| 3          | 139014.42 |
| 4          | 136847.16 |
| 5          | 110699.77 |
| 6          | 163379.56 |

## `produtos_mais_vendidos.sql` (Top 10 por volume)

| id_produto       | nome_produto            | total_vendido |
| ---------------- | ----------------------- | ------------- |
| prd_bf5d8671f7a9 | Placa Mãe B450          | 134           |
| prd_2293732b7542 | Cortina Blackout        | 130           |
| prd_4ee65ed59110 | Frigideira Antiaderente | 124           |
| prd_2cbafff50c72 | Sabonete Facial         | 112           |
| prd_686e2aab873d | Blusa de Frio           | 110           |
| prd_334f4a32f979 | Persiana Vertical       | 108           |
| prd_30518d908a92 | Cinto de Couro          | 107           |
| prd_a4025bac91a7 | Óculos de Sol           | 104           |
| prd_d22d1b8b1502 | Camisa Social           | 103           |
| prd_045813f96891 | Cardigan de Lã          | 102           |

## `produtos_maior_receita.sql` (Top 10 por faturamento)

| nome_produto             | receita_total |
| ------------------------ | ------------- |
| Fone de Ouvido Esportivo | 120457.54     |
| Camisa Social            | 115794.92     |
| Necessaire               | 63668.43      |
| Persiana Vertical        | 46897.53      |
| Calça Jeans Skinny       | 41313.34      |
| Condicionador Hidratante | 31587.75      |
| Shorts Jeans             | 28431.49      |
| Garrafa Térmica 1L       | 24221.94      |
| Vestido Floral           | 24132.62      |
| Notebook Inspiron 15     | 22107.07      |

## `receita_por_canal.sql`

| canal_venda | receita_total |
| ----------- | ------------- |
| ecommerce   | 705486.21     |
| loja_fisica | 268591.07     |

## `receita_por_categoria.sql`

| categoria   | receita_total |
| ----------- | ------------- |
| Moda        | 248124.15     |
| Áudio       | 137061.47     |
| Acessórios  | 120909.94     |
| Casa        | 112704.52     |
| Cozinha     | 85059.89      |
| Beleza      | 66852.52      |
| Eletrônicos | 62826.28      |
| Informática | 61410.87      |
| Games       | 50176.04      |
| Esporte     | 24711.59      |

## `top_clientes.sql` (Top 10 clientes)

| id_cliente       | nome_cliente          | receita_total |
| ---------------- | --------------------- | ------------- |
| cus_2b1b3e2a1515 | Ana Sophia Pereira    | 30716.63      |
| cus_25d1cb23f872 | Melissa Pastor        | 30211.93      |
| cus_c3944101594c | Murilo da Mata        | 28285.82      |
| cus_fa3a88d1ccef | Dr. Benício Gomes     | 27424.23      |
| cus_f64907d41a69 | Henrique da Conceição | 26687.99      |
| cus_b0026583b709 | Dra. Mariane Pacheco  | 25454.83      |
| cus_4e62d52db97a | Josué Souza           | 24750.17      |
| cus_c9cd13d1ae9f | Srta. Yasmin Siqueira | 23674.10      |
| cus_3580317ddeab | Bella Borges          | 22865.99      |
| cus_0343c0763f76 | Vitor Gabriel da Luz  | 22734.53      |

## `comparacao_precos_concorrencia.sql` (Amostra dos maiores gaps)

| nome_produto          | preco_atual | preco_medio_concorrencia | diferenca_percentual |
| --------------------- | ----------- | ------------------------ | -------------------- |
| Tênis Nike Air Max    | 68.99       | 34.49                    | 100.03               |
| Tênis Puma Future     | 123.99      | 61.99                    | 100.02               |
| Tênis Nike Dunk       | 95.90       | 47.95                    | 100.00               |
| Tênis Puma Speedcat   | 451.90      | 225.95                   | 100.00               |
| Tênis Nike Blazer     | 37.90       | 18.95                    | 100.00               |

## `concorrente_mais_barato.sql` (Amostra)

| nome_produto           | nome_concorrente | preco_concorrente | ranking |
| ---------------------- | ---------------- | ----------------- | ------- |
| Espelho de Parede      | Magalu           | 167.48            | 1       |
| HD Externo 1TB         | Mercado Livre    | 238.13            | 1       |
| Controle Xbox          | Amazon           | 219.90            | 1       |
| Memória RAM 8GB        | Shopee           | 575.92            | 1       |
| Cardigan de Lã         | Amazon           | 135.84            | 1       |

## `produtos_criticos_preco.sql` (Amostra)

| nome_produto     | total_vendido | preco_atual | menor_preco | diferenca_percentual |
| ---------------- | ------------- | ----------- | ----------- | -------------------- |
| Placa Mãe B450   | 134           | 119.90      | 113.91      | 5.26                 |
| Cortina Blackout | 130           | 68.90       | 65.45       | 5.27                 |
