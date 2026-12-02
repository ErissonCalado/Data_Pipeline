# Projeto de Engenharia de Dados — Pipeline de Varejo

Este projeto simula um pipeline de Engenharia de Dados para um cenário de varejo, utilizando dados de clientes, produtos, vendas e preços de concorrentes.

O objetivo é construir um fluxo completo de dados, desde arquivos armazenados em um Data Lake até a criação de modelos analíticos com dbt em arquitetura medalhão.

## Objetivo do projeto

O projeto foi desenvolvido para demonstrar habilidades práticas em Engenharia de Dados, incluindo:

* Ingestão de dados a partir de arquivos Parquet;
* Leitura de dados em Data Lake compatível com S3;
* Carregamento de dados em PostgreSQL/Supabase;
* Organização de consultas SQL analíticas;
* Modelagem com dbt em arquitetura medalhão;
* Separação de responsabilidades em código Python;
* Uso de variáveis de ambiente para proteger credenciais;
* Versionamento com Git e GitHub.

## Arquitetura

Fluxo geral do projeto:

```mermaid
flowchart LR
    A["CSVs Brutos (data/)"] -->|upload_datalake.py| B["Parquet no Data Lake (Supabase S3)"]
    B -->|ler_datalake.py + database.py| C["PostgreSQL / Supabase (public)"]
    C -->|sql/| D["Consultas SQL Analíticas"]
    C -->|dbt| E["Bronze (Views)"]
    E --> F["Silver (Tabelas Limpas)"]
    F --> G["Gold (KPIs Sales / CS / Pricing)"]
```

## Tecnologias utilizadas

* Python
* Pandas
* Boto3
* PyArrow
* SQLAlchemy
* PostgreSQL
* Supabase Storage
* Supabase Database
* SQL
* dbt Cloud
* Git e GitHub
* uv

## Estrutura do projeto

```text
projeto_stack01/
├── .github/workflows/ci.yml
├── data/
│   ├── clientes.csv
│   ├── preco_competidores.csv
│   ├── produtos.csv
│   └── vendas.csv
├── src/
│   ├── __init__.py
│   ├── config.py
│   ├── upload_datalake.py
│   ├── ler_datalake.py
│   ├── database.py
│   └── main.py
├── sql/
│   ├── README.md
│   ├── resultados_exemplos.md
│   ├── analise_temporal.sql
│   ├── comparacao_precos_concorrencia.sql
│   ├── concorrente_mais_barato.sql
│   ├── produtos_criticos_preco.sql
│   ├── produtos_maior_receita.sql
│   ├── produtos_mais_vendidos.sql
│   ├── produtos_ticket_medio.sql
│   ├── receita_por_canal.sql
│   ├── receita_por_categoria.sql
│   ├── receita_por_marca.sql
│   ├── resumo_concorrentes.sql
│   ├── segmentacao_clientes.sql
│   └── top_clientes.sql
├── dbt/
│   ├── models/
│   │   ├── _sources.yml
│   │   ├── bronze/
│   │   ├── silver/
│   │   └── gold/
│   ├── macros/
│   ├── tests/
│   ├── dbt_project.yml
│   ├── profiles.yml.example
│   └── README.md
├── tests/
│   ├── test_pipeline.py
│   └── test_sql_and_dbt_integrity.py
├── .env.example
├── .gitignore
├── pyproject.toml
├── uv.lock
└── README.md
```

## Camadas do projeto

### 1. Data Lake

Os arquivos `.parquet` são armazenados no Supabase Storage, acessado por uma API compatível com S3.

Arquivos utilizados:

* `clientes.parquet`
* `produtos.parquet`
* `vendas.parquet`
* `preco_competidores.parquet`

### 2. Pipeline Python

A pasta `src/` contém o pipeline responsável por:

1. Ler as variáveis de ambiente;
2. Conectar ao Data Lake;
3. Ler os arquivos Parquet;
4. Conectar ao PostgreSQL/Supabase;
5. Salvar os dados como tabelas no banco;
6. Validar a quantidade de linhas carregadas.

Arquivos principais:

| Arquivo              | Responsabilidade                                         |
| -------------------- | -------------------------------------------------------- |
| `config.py`          | Lê e valida variáveis do `.env` e configura logging      |
| `upload_datalake.py` | Converte os CSVs de `data/` para Parquet e envia ao S3   |
| `ler_datalake.py`    | Conecta ao Data Lake e lê arquivos Parquet               |
| `database.py`        | Conecta ao PostgreSQL e atualiza tabelas preservando views |
| `main.py`            | Orquestra o pipeline completo (com `--upload-raw` opcional) |

### 3. SQL Analytics

A pasta `sql/` contém consultas analíticas criadas para explorar os dados carregados no PostgreSQL/Supabase.

As análises respondem perguntas como:

* Quais produtos vendem mais?
* Quais produtos geram mais receita?
* Quais clientes possuem maior valor para o negócio?
* Quais canais geram mais faturamento?
* Quais categorias têm melhor desempenho?
* Quais produtos estão acima ou abaixo do preço dos concorrentes?

### 4. dbt — Arquitetura Medalhão

A pasta `dbt/` contém os modelos dbt organizados em arquitetura medalhão.

Camadas:

| Camada | Descrição                                                          |
| ------ | ------------------------------------------------------------------ |
| Bronze | Modelos próximos às tabelas brutas carregadas pelo pipeline Python |
| Silver | Modelos tratados, padronizados e tipados                           |
| Gold   | Modelos analíticos finais para consumo                             |

Fluxo dbt:

```text
Tabelas brutas no PostgreSQL
        ↓
Bronze
        ↓
Silver
        ↓
Gold
```

## Configuração do ambiente

Este projeto utiliza variáveis de ambiente para proteger credenciais.

Crie um arquivo `.env` com base no `.env.example`:

```bash
cp .env.example .env
```

Variáveis necessárias:

```env
S3_ENDPOINT_URL=
AWS_REGION=
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
BUCKET_NAME=
DATABASE_URL=
```

O arquivo `.env` não deve ser enviado ao GitHub.

## Instalação das dependências

Este projeto utiliza `uv` para gerenciamento do ambiente Python.

Para instalar as dependências:

```bash
uv sync
```

Ou, caso esteja configurando do zero:

```bash
uv add boto3 pandas pyarrow python-dotenv sqlalchemy psycopg2-binary
```

## Como executar o pipeline Python

A partir da raiz do projeto, execute:

```bash
uv run python src/main.py
```

Para também converter os CSVs de `data/` para Parquet e enviar ao Data Lake antes da ingestão:

```bash
uv run python src/main.py --upload-raw
```

Para executar os testes unitários e de integridade:

```bash
uv run python -m unittest discover -s tests -v
```

## Como executar as consultas SQL

As consultas da pasta `sql/` podem ser executadas em:

* SQL Editor do Supabase;
* DBeaver;
* pgAdmin;
* DataGrip;
* outro cliente PostgreSQL.

As tabelas precisam estar carregadas no banco antes da execução das consultas. Exemplos de saída estão documentados em [`sql/resultados_exemplos.md`](sql/resultados_exemplos.md).

## Execução do dbt

A etapa dbt foi estruturada para execução no dbt Cloud ou localmente (usando [`dbt/profiles.yml.example`](dbt/profiles.yml.example) como base), conectada ao banco PostgreSQL/Supabase.

O dbt organiza as transformações analíticas nas camadas:

```text
Bronze → Silver → Gold
```

Os modelos estão versionados na pasta `dbt/`.

## Principais aprendizados

Este projeto demonstra conhecimentos em:

* Criação de pipeline de dados com Python;
* Leitura de arquivos Parquet em Data Lake;
* Uso de Storage compatível com S3;
* Integração com PostgreSQL/Supabase;
* Escrita de consultas SQL analíticas;
* Organização de projeto com múltiplas camadas;
* Modelagem com dbt;
* Arquitetura medalhão;
* Boas práticas com `.env`, `.env.example` e `.gitignore`;
* Versionamento de projeto de dados no GitHub.

## Status do projeto

Pipeline completo implementado com ingestão CSV → Parquet → S3 → PostgreSQL, consultas SQL analíticas, modelagem Medalhão no dbt (com macros, `schema.yml` e testes singulares), testes automatizados e workflow de CI no GitHub Actions.
