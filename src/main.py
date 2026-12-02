import argparse
import logging
from typing import Iterable, Optional

try:
    from src import config
    from src.database import save_dataframe_to_postgres, test_connection, validate_table
    from src.ler_datalake import PARQUET_FILES, read_all_parquet_files
    from src.upload_datalake import upload_csv_files_to_datalake
except ImportError:  # Permite execução direta via `python src/main.py`
    import config
    from database import save_dataframe_to_postgres, test_connection, validate_table
    from ler_datalake import PARQUET_FILES, read_all_parquet_files
    from upload_datalake import upload_csv_files_to_datalake


logger = logging.getLogger(__name__)


def run_pipeline(
    upload_raw: bool = False,
    files: Optional[Iterable[str]] = None,
) -> bool:
    """Executa o pipeline completo Data Lake (S3) -> PostgreSQL."""
    logger.info("Iniciando pipeline Data Lake -> PostgreSQL...")

    if upload_raw:
        logger.info("Enviando arquivos CSV locais para o Data Lake em formato Parquet...")
        upload_csv_files_to_datalake()

    if not test_connection():
        logger.error("Pipeline interrompido por erro de conexão com o banco.")
        return False

    target_files = list(files) if files is not None else PARQUET_FILES
    logger.info("Lendo arquivos Parquet do Data Lake...")
    dataframes = read_all_parquet_files(files=target_files)

    logger.info("Salvando tabelas no PostgreSQL...")
    for table_name, df in dataframes.items():
        logger.info("Processando tabela: %s (%d linhas)", table_name, len(df))
        save_dataframe_to_postgres(df=df, table_name=table_name)
        loaded_rows = validate_table(table_name)
        if loaded_rows != len(df):
            raise RuntimeError(
                f"Divergência de contagem na tabela '{table_name}': "
                f"esperado={len(df)}, gravado={loaded_rows}"
            )

    logger.info("Pipeline finalizado com sucesso!")
    return True


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Orquestra a ingestão do Data Lake S3 para o PostgreSQL."
    )
    parser.add_argument(
        "--upload-raw",
        action="store_true",
        help="Converte e envia os CSVs de data/ para o bucket antes da ingestão.",
    )
    args = parser.parse_args()

    config.configure_logging()
    success = run_pipeline(upload_raw=args.upload_raw)
    if not success:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
