import os
import functools

from google.cloud.sql.connector import Connector
import pg8000.dbapi as pg8000

_INSTANCE_NAME = os.environ["INSTANCE_NAME"]
_DB_USER = os.environ["DB_USER"]
_DB_PASS = os.environ["DB_PASSWORD"]
_DB_NAME = os.environ["DB_NAME"]


@functools.cache
def _get_conn():
    connector = Connector()
    return connector.connect(
        _INSTANCE_NAME,
        "pg8000",
        user=_DB_USER,
        password=_DB_PASS,
        db=_DB_NAME,
        ip_type="PUBLIC",
        enable_iam_auth=False,
    )


def query_all(sql, params=None):
    conn = _get_conn()
    cur = conn.cursor()
    if params:
        cur.execute(sql, params)
    else:
        cur.execute(sql)
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    cur.close()
    return [dict(zip(cols, r)) for r in rows]


def query_one(sql, params=None):
    conn = _get_conn()
    cur = conn.cursor()
    if params:
        cur.execute(sql, params)
    else:
        cur.execute(sql)
    row = cur.fetchone()
    cur.close()
    return row
