import io
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import MagicMock, patch

import pandas as pd
from sqlalchemy import create_engine, text

from src import config, database, ler_datalake, main, upload_datalake


class TestConfig(unittest.TestCase):
    def test_validate_s3_config_raises_when_missing(self):
        with (
            patch.object(config, "S3_ENDPOINT_URL", None),
            patch.object(config, "AWS_REGION", None),
            patch.object(config, "AWS_ACCESS_KEY_ID", None),
            patch.object(config, "AWS_SECRET_ACCESS_KEY", None),
            patch.object(config, "BUCKET_NAME", None),
            patch.dict(os.environ, {}, clear=True),
        ):
            with self.assertRaises(ValueError) as ctx:
                config.validate_s3_config()
            self.assertIn("S3_ENDPOINT_URL", str(ctx.exception))

    def test_validate_database_config_raises_when_missing(self):
        with (
            patch.object(config, "DATABASE_URL", None),
            patch.dict(os.environ, {}, clear=True),
        ):
            with self.assertRaises(ValueError):
                config.validate_database_config()


class TestDatalake(unittest.TestCase):
    def _make_parquet_bytes(self, df: pd.DataFrame) -> bytes:
        buf = io.BytesIO()
        df.to_parquet(buf, index=False)
        return buf.getvalue()

    def test_list_and_read_all_parquet_files(self):
        df_clientes = pd.DataFrame({"id_cliente": ["c1"], "nome_cliente": ["Ana"]})
        payload = self._make_parquet_bytes(df_clientes)

        mock_s3 = MagicMock()
        mock_s3.list_objects_v2.return_value = {
            "Contents": [{"Key": "clientes.parquet"}]
        }
        mock_s3.get_object.return_value = {"Body": io.BytesIO(payload)}

        keys = ler_datalake.list_bucket_files(s3_client=mock_s3, bucket_name="bucket-test")
        self.assertEqual(keys, ["clientes.parquet"])

        dfs = ler_datalake.read_all_parquet_files(
            files=["clientes.parquet"],
            s3_client=mock_s3,
            bucket_name="bucket-test",
        )
        self.assertIn("clientes", dfs)
        pd.testing.assert_frame_equal(dfs["clientes"], df_clientes)

    def test_upload_csv_files_to_datalake(self):
        mock_s3 = MagicMock()
        uploaded = upload_datalake.upload_csv_files_to_datalake(
            data_dir=config.DATA_DIR,
            s3_client=mock_s3,
            bucket_name="bucket-test",
        )
        self.assertEqual(set(uploaded.keys()), set(config.PARQUET_FILES))
        self.assertEqual(mock_s3.put_object.call_count, len(config.PARQUET_FILES))

    def test_upload_missing_csv_raises(self):
        with tempfile.TemporaryDirectory() as tmpdir:
            with self.assertRaises(FileNotFoundError):
                upload_datalake.upload_csv_files_to_datalake(
                    data_dir=Path(tmpdir),
                    s3_client=MagicMock(),
                    bucket_name="bucket-test",
                )


class TestDatabase(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine("sqlite:///:memory:")

    def tearDown(self):
        self.engine.dispose()

    def test_save_and_reload_preserves_dependent_view(self):
        df1 = pd.DataFrame({"id": [1, 2], "valor": [10.0, 20.0]})
        database.save_dataframe_to_postgres(df1, "vendas_teste", engine=self.engine)
        self.assertEqual(database.validate_table("vendas_teste", engine=self.engine), 2)

        with self.engine.begin() as conn:
            conn.execute(text("CREATE VIEW vw_vendas_teste AS SELECT * FROM vendas_teste"))

        df2 = pd.DataFrame({"id": [3], "valor": [30.0]})
        database.save_dataframe_to_postgres(df2, "vendas_teste", engine=self.engine)
        self.assertEqual(database.validate_table("vendas_teste", engine=self.engine), 1)

        with self.engine.connect() as conn:
            view_rows = conn.execute(text("SELECT COUNT(*) FROM vw_vendas_teste")).scalar()
        self.assertEqual(view_rows, 1)

    def test_invalid_table_name_rejected(self):
        df = pd.DataFrame({"id": [1]})
        with self.assertRaises(ValueError):
            database.save_dataframe_to_postgres(df, "vendas; DROP TABLE x", engine=self.engine)


class TestMainPipeline(unittest.TestCase):
    def test_run_pipeline_returns_false_when_db_fails(self):
        with patch.object(main, "test_connection", return_value=False):
            self.assertFalse(main.run_pipeline())

    def test_run_pipeline_executes_full_flow(self):
        sample_dfs = {
            "clientes": pd.DataFrame({"id_cliente": ["c1", "c2"]}),
        }
        with (
            patch.object(main, "upload_csv_files_to_datalake") as mock_upload,
            patch.object(main, "test_connection", return_value=True),
            patch.object(main, "read_all_parquet_files", return_value=sample_dfs),
            patch.object(main, "save_dataframe_to_postgres") as mock_save,
            patch.object(main, "validate_table", return_value=2),
        ):
            ok = main.run_pipeline(upload_raw=True, files=["clientes.parquet"])

        self.assertTrue(ok)
        mock_upload.assert_called_once()
        mock_save.assert_called_once()


if __name__ == "__main__":
    unittest.main()
