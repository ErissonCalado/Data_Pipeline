import argparse
import io
import logging
from pathlib import Path
from typing import Dict, Iterable, Optional

from botocore.exceptions import BotoCoreError, ClientError
import pandas as pd

try:
    from src import config
    from src.ler_datalake import get_s3_client
except ImportError:  # Permite execução direta via `python src/upload_datalake.py`
    import config
    from ler_datalake import get_s3_client


logger = logging.getLogger(__name__)


def csv_to_parquet_bytes(
    csv_path: Path,
    datetime_columns: Optional[Iterable[str]] = None,
) -> bytes:
    """Lê um arquivo CSV, converte colunas temporais e serializa para bytes Parquet."""
    df = pd.read_csv(csv_path)

    for col in datetime_columns or []:
        if col in df.columns:
            df[col] = pd.to_datetime(df[col])

    buffer = io.BytesIO()
    df.to_parquet(buffer, index=False)
    buffer.seek(0)
    return buffer.getvalue()


def upload_csv_files_to_datalake(
    data_dir: Path = config.DATA_DIR,
    s3_client=None,
    bucket_name: Optional[str] = None,
) -> Dict[str, int]:
    """Converte todos os CSVs da pasta data/ para Parquet e envia para o Data Lake S3."""
    client = s3_client or get_s3_client()
    bucket = bucket_name or config.BUCKET_NAME
    if not bucket:
        raise ValueError("BUCKET_NAME não configurado.")

    uploaded: Dict[str, int] = {}

    for parquet_file in config.PARQUET_FILES:
        table_name = parquet_file.removesuffix(".parquet")
        csv_path = data_dir / f"{table_name}.csv"
        if not csv_path.exists():
            raise FileNotFoundError(f"Arquivo CSV não encontrado: {csv_path}")

        dt_cols = config.DATASET_DATETIME_COLUMNS.get(table_name, [])
        payload = csv_to_parquet_bytes(csv_path, datetime_columns=dt_cols)

        try:
            client.put_object(
                Bucket=bucket,
                Key=parquet_file,
                Body=payload,
                ContentType="application/octet-stream",
            )
        except (BotoCoreError, ClientError) as exc:
            logger.error("Erro ao enviar '%s' para o bucket '%s': %s", parquet_file, bucket, exc)
            raise

        uploaded[parquet_file] = len(payload)
        logger.info("Upload concluído: '%s' (%d bytes).", parquet_file, len(payload))

    return uploaded


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Converte arquivos CSV de data/ para Parquet e envia ao Data Lake S3."
    )
    parser.add_argument(
        "--data-dir",
        type=Path,
        default=config.DATA_DIR,
        help="Diretório contendo os arquivos CSV brutos.",
    )
    args = parser.parse_args()

    config.configure_logging()
    upload_csv_files_to_datalake(data_dir=args.data_dir)


if __name__ == "__main__":
    main()
