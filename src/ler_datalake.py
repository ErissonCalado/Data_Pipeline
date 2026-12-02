import io
import logging
from typing import Dict, Iterable, List, Optional

import boto3
from botocore.exceptions import BotoCoreError, ClientError
import pandas as pd

try:
    from src import config
except ImportError:  # Permite execução direta via `python src/ler_datalake.py`
    import config


logger = logging.getLogger(__name__)

PARQUET_FILES = config.PARQUET_FILES


def get_s3_client():
    """Cria e retorna um cliente S3 validando as credenciais configuradas."""
    config.validate_s3_config()
    return boto3.client(
        "s3",
        region_name=config.AWS_REGION,
        endpoint_url=config.S3_ENDPOINT_URL,
        aws_access_key_id=config.AWS_ACCESS_KEY_ID,
        aws_secret_access_key=config.AWS_SECRET_ACCESS_KEY,
    )


def list_bucket_files(
    s3_client=None,
    bucket_name: Optional[str] = None,
) -> List[str]:
    """Lista as chaves de objetos presentes no bucket S3."""
    client = s3_client or get_s3_client()
    bucket = bucket_name or config.BUCKET_NAME
    if not bucket:
        raise ValueError("BUCKET_NAME não configurado.")

    try:
        response = client.list_objects_v2(Bucket=bucket)
    except (BotoCoreError, ClientError) as exc:
        logger.error("Erro ao listar arquivos do bucket '%s': %s", bucket, exc)
        raise

    return [obj["Key"] for obj in response.get("Contents", [])]


def read_parquet_from_s3(
    file_key: str,
    s3_client=None,
    bucket_name: Optional[str] = None,
) -> pd.DataFrame:
    """Lê um único arquivo Parquet do Data Lake S3 e retorna um DataFrame."""
    client = s3_client or get_s3_client()
    bucket = bucket_name or config.BUCKET_NAME
    if not bucket:
        raise ValueError("BUCKET_NAME não configurado.")

    try:
        response = client.get_object(Bucket=bucket, Key=file_key)
        content = response["Body"].read()
    except (BotoCoreError, ClientError) as exc:
        logger.error("Erro ao ler '%s' do bucket '%s': %s", file_key, bucket, exc)
        raise

    return pd.read_parquet(io.BytesIO(content))


def read_all_parquet_files(
    files: Iterable[str] = PARQUET_FILES,
    s3_client=None,
    bucket_name: Optional[str] = None,
) -> Dict[str, pd.DataFrame]:
    """Lê todos os arquivos Parquet configurados e retorna um dicionário {tabela: DataFrame}."""
    client = s3_client or get_s3_client()
    bucket = bucket_name or config.BUCKET_NAME
    dataframes: Dict[str, pd.DataFrame] = {}

    for file_key in files:
        logger.info("Lendo arquivo '%s' do bucket '%s'...", file_key, bucket)
        df = read_parquet_from_s3(
            file_key=file_key,
            s3_client=client,
            bucket_name=bucket,
        )
        table_name = file_key.removesuffix(".parquet")
        dataframes[table_name] = df
        logger.info(
            "Arquivo '%s' carregado (%d linhas, %d colunas).",
            file_key,
            df.shape[0],
            df.shape[1],
        )

    return dataframes


if __name__ == "__main__":
    config.configure_logging()
    s3 = get_s3_client()
    logger.info("Arquivos no bucket:")
    for key in list_bucket_files(s3_client=s3):
        logger.info("- %s", key)

    dfs = read_all_parquet_files(s3_client=s3)
    for name, frame in dfs.items():
        logger.info("Tabela '%s': shape=%s\n%s", name, frame.shape, frame.head())
