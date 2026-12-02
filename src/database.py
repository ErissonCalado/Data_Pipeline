import logging
import re
from typing import Optional

import pandas as pd
from sqlalchemy import create_engine, inspect, text
from sqlalchemy.engine import Engine
from sqlalchemy.exc import SQLAlchemyError

try:
    from src import config
except ImportError:  # Permite execução direta via `python src/database.py`
    import config


logger = logging.getLogger(__name__)

_SAFE_IDENTIFIER = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def _validate_identifier(name: str, kind: str = "identificador") -> str:
    if not _SAFE_IDENTIFIER.fullmatch(name):
        raise ValueError(f"{kind} inválido: {name!r}")
    return name


def get_db_engine(database_url: Optional[str] = None) -> Engine:
    """Cria uma Engine SQLAlchemy usando a DATABASE_URL configurada."""
    url = database_url or config.validate_database_config()
    return create_engine(url)


db_engine: Optional[Engine] = (
    create_engine(config.DATABASE_URL) if config.DATABASE_URL else None
)


def _resolve_engine(engine: Optional[Engine]) -> Engine:
    if engine is not None:
        return engine
    if db_engine is not None:
        return db_engine
    return get_db_engine()


def test_connection(engine: Optional[Engine] = None) -> bool:
    """Testa a conectividade com o banco de dados."""
    try:
        resolved = _resolve_engine(engine)
        with resolved.connect() as conn:
            conn.execute(text("SELECT 1"))
        logger.info("Conexão com o banco de dados bem-sucedida!")
        return True
    except (SQLAlchemyError, ValueError) as exc:
        logger.error("Erro ao conectar ao banco de dados: %s", exc)
        return False


def save_dataframe_to_postgres(
    df: pd.DataFrame,
    table_name: str,
    engine: Optional[Engine] = None,
    schema: Optional[str] = None,
) -> None:
    """Salva um DataFrame no banco preservando views dependentes quando a tabela já existe."""
    safe_table = _validate_identifier(table_name, "nome de tabela")
    safe_schema = _validate_identifier(schema, "schema") if schema else None
    resolved = _resolve_engine(engine)

    inspector = inspect(resolved)
    table_exists = inspector.has_table(safe_table, schema=safe_schema)

    if table_exists:
        existing_cols = [
            col["name"] for col in inspector.get_columns(safe_table, schema=safe_schema)
        ]
        if set(existing_cols) == set(df.columns):
            qualified = (
                f'"{safe_schema}"."{safe_table}"'
                if safe_schema
                else f'"{safe_table}"'
            )
            with resolved.begin() as conn:
                if resolved.dialect.name == "sqlite":
                    conn.execute(text(f"DELETE FROM {qualified}"))
                else:
                    conn.execute(text(f"TRUNCATE TABLE {qualified}"))
            df.to_sql(
                name=safe_table,
                con=resolved,
                schema=safe_schema,
                if_exists="append",
                index=False,
                chunksize=1000,
            )
            logger.info("Tabela '%s' atualizada com sucesso (truncate + append).", safe_table)
            return

    df.to_sql(
        name=safe_table,
        con=resolved,
        schema=safe_schema,
        if_exists="replace",
        index=False,
        chunksize=1000,
    )
    logger.info("Tabela '%s' salva com sucesso.", safe_table)


def validate_table(
    table_name: str,
    engine: Optional[Engine] = None,
    schema: Optional[str] = None,
) -> int:
    """Consulta e retorna o total de linhas gravadas na tabela."""
    safe_table = _validate_identifier(table_name, "nome de tabela")
    safe_schema = _validate_identifier(schema, "schema") if schema else None
    resolved = _resolve_engine(engine)

    qualified = (
        f'"{safe_schema}"."{safe_table}"' if safe_schema else f'"{safe_table}"'
    )
    query = text(f"SELECT COUNT(*) AS total_linhas FROM {qualified}")

    df_result = pd.read_sql_query(query, resolved)
    total_linhas = int(df_result.loc[0, "total_linhas"])
    logger.info("Tabela '%s': %d linhas.", safe_table, total_linhas)
    return total_linhas


if __name__ == "__main__":
    config.configure_logging()
    test_connection()
