from pathlib import Path
import unittest


BASE_DIR = Path(__file__).resolve().parent.parent
SQL_DIR = BASE_DIR / "sql"
DBT_DIR = BASE_DIR / "dbt"


class TestSqlAndDbtIntegrity(unittest.TestCase):
    def test_sql_files_have_no_raw_markdown_tables(self):
        sql_files = list(SQL_DIR.glob("*.sql"))
        self.assertGreaterEqual(len(sql_files), 10)
        for sql_file in sql_files:
            content = sql_file.read_text(encoding="utf-8")
            for idx, line in enumerate(content.splitlines(), start=1):
                self.assertFalse(
                    line.lstrip().startswith("|"),
                    f"{sql_file.name}:{idx} contém tabela Markdown sem comentário SQL.",
                )

    def test_dbt_documentation_and_tests_exist(self):
        expected_files = [
            DBT_DIR / "models" / "_sources.yml",
            DBT_DIR / "models" / "bronze" / "_bronze.yml",
            DBT_DIR / "models" / "silver" / "_silver.yml",
            DBT_DIR / "models" / "gold" / "_gold.yml",
            DBT_DIR / "profiles.yml.example",
            DBT_DIR / "macros" / "classificar_segmento_cliente.sql",
            DBT_DIR / "macros" / "calcular_variacao_percentual.sql",
            DBT_DIR / "tests" / "assert_vendas_gold_receita_positiva.sql",
            DBT_DIR / "tests" / "assert_clientes_segmentacao_valores_validos.sql",
        ]
        for path in expected_files:
            self.assertTrue(path.exists(), f"Arquivo esperado não encontrado: {path}")


if __name__ == "__main__":
    unittest.main()
