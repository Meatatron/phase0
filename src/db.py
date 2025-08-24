# src/db.py
import os
from pathlib import Path
from typing import Any, Iterable

from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine

__all__ = ["get_engine", "q", "exec_many"]


def get_engine() -> Engine:
    # 项目根：src/db.py 的上上级
    root = Path(__file__).resolve().parents[1]
    load_dotenv(dotenv_path=root / ".env", override=True)
    url = (
        f"postgresql+psycopg://{os.getenv('POSTGRES_USER')}:{os.getenv('POSTGRES_PASSWORD')}"
        f"@{os.getenv('POSTGRES_HOST')}:{os.getenv('POSTGRES_PORT')}/{os.getenv('POSTGRES_DB')}"
    )
    return create_engine(url)


def q(engine: Engine, sql: str, params: dict | None = None):
    """简易查询：返回 pandas.DataFrame"""
    import pandas as pd

    with engine.connect() as conn:
        return pd.read_sql(text(sql), conn, params=params)


def exec_many(engine: Engine, sql: str, rows: Iterable[dict[str, Any]]):
    """批量执行带命名参数的语句，如 :note"""
    with engine.begin() as conn:
        conn.execute(text(sql), list(rows))
