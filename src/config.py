import logging
import os
from pathlib import Path

from dotenv import find_dotenv, load_dotenv


load_dotenv(find_dotenv())

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"

S3_ENDPOINT_URL = os.getenv("S3_ENDPOINT_URL")
AWS_REGION = os.getenv("AWS_REGION")
AWS_ACCESS_KEY_ID = os.getenv("AWS_ACCESS_KEY_ID")
AWS_SECRET_ACCESS_KEY = os.getenv("AWS_SECRET_ACCESS_KEY")
BUCKET_NAME = os.getenv("BUCKET_NAME")

DATABASE_URL = os.getenv("DATABASE_URL")

PARQUET_FILES = [
    "clientes.parquet",
    "produtos.parquet",
    "vendas.parquet",
    "preco_competidores.parquet",
]

DATASET_DATETIME_COLUMNS = {
    "clientes": ["data_cadastro"],
    "produtos": ["data_criacao"],
    "vendas": ["data_venda"],
    "preco_competidores": ["data_coleta"],
}


def configure_logging(level: int = logging.INFO) -> logging.Logger:
    """Configura o logging padrão do pipeline."""
    logging.basicConfig(
        level=level,
        format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
    )
    return logging.getLogger("pipeline")


def validate_s3_config() -> None:
    """Valida se todas as variáveis obrigatórias do Data Lake S3 estão definidas."""
    required = {
        "S3_ENDPOINT_URL": S3_ENDPOINT_URL or os.getenv("S3_ENDPOINT_URL"),
        "AWS_REGION": AWS_REGION or os.getenv("AWS_REGION"),
        "AWS_ACCESS_KEY_ID": AWS_ACCESS_KEY_ID or os.getenv("AWS_ACCESS_KEY_ID"),
        "AWS_SECRET_ACCESS_KEY": AWS_SECRET_ACCESS_KEY or os.getenv("AWS_SECRET_ACCESS_KEY"),
        "BUCKET_NAME": BUCKET_NAME or os.getenv("BUCKET_NAME"),
    }
    missing = [key for key, value in required.items() if not value]
    if missing:
        raise ValueError(
            f"Variáveis de ambiente S3 ausentes no .env: {', '.join(missing)}"
        )


def validate_database_config() -> str:
    """Valida e retorna a URL de conexão com o PostgreSQL."""
    db_url = DATABASE_URL or os.getenv("DATABASE_URL")
    if not db_url:
        raise ValueError("Variável de ambiente DATABASE_URL não encontrada no .env")
    return db_url
