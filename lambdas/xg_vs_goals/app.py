import json
import os

try:
    import pg8000.dbapi
    PG_AVAILABLE = True
except ImportError:
    PG_AVAILABLE = False

try:
    from pymongo import MongoClient
    MONGO_AVAILABLE = True
except ImportError:
    MONGO_AVAILABLE = False


def cors_headers():
    return {
        "Access-Control-Allow-Origin": "*",
        "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type",
    }


def get_pg():
    return pg8000.dbapi.connect(
        host=os.environ.get("PG_HOST", "postgres"),
        port=int(os.environ.get("PG_PORT", 5432)),
        user=os.environ.get("PG_USER", "appuser"),
        password=os.environ.get("PG_PASSWORD", "apppassword"),
        database=os.environ.get("PG_DB", "appdb"),
    )


def get_mongo():
    client = MongoClient(
        host=os.environ.get("MONGO_HOST", "mongo"),
        port=int(os.environ.get("MONGO_PORT", 27017)),
        username=os.environ.get("MONGO_USER", "mongoadmin"),
        password=os.environ.get("MONGO_PASSWORD", "mongopassword"),
        authSource="admin",
    )
    return client, client[os.environ.get("MONGO_DB", "appdb")]


def fetch_all(conn, sql, params=None):
    cur = conn.cursor()
    if params:
        cur.execute(sql, params)
    else:
        cur.execute(sql)
    cols = [d[0] for d in cur.description]
    rows = cur.fetchall()
    cur.close()
    return [dict(zip(cols, r)) for r in rows]


def agg_postgres():
    conn = get_pg()
    rows = fetch_all(conn, """
        SELECT team AS label,
               AVG(expected_goals_xg) AS x,
               AVG(goals) AS y
        FROM jugadores_fifa
        GROUP BY team
        ORDER BY team
    """)
    conn.close()
    return {
        "labels": [r["label"] for r in rows],
        "x": [float(r["x"]) for r in rows],
        "y": [float(r["y"]) for r in rows],
    }


def agg_mongo():
    client, db = get_mongo()
    pipeline = [
        {
            "$group": {
                "_id": "$team",
                "x": {"$avg": "$expected_goals_xg"},
                "y": {"$avg": "$goals"},
            }
        },
        {"$sort": {"_id": 1}},
        {"$project": {"_id": 0, "label": "$_id", "x": 1, "y": 1}},
    ]
    rows = list(db.jugadores.aggregate(pipeline))
    client.close()
    return {
        "labels": [r["label"] for r in rows],
        "x": [float(r["x"]) for r in rows],
        "y": [float(r["y"]) for r in rows],
    }


def handler(event, context):
    if event.get("requestContext", {}).get("http", {}).get("method") == "OPTIONS":
        return {"statusCode": 204, "headers": cors_headers(), "body": ""}

    result = {}
    if PG_AVAILABLE:
        try:
            result["postgres"] = agg_postgres()
        except Exception as e:
            result["postgres"] = {"error": str(e)}
    else:
        result["postgres"] = {"error": "pg8000 not installed"}

    if MONGO_AVAILABLE:
        try:
            result["mongo"] = agg_mongo()
        except Exception as e:
            result["mongo"] = {"error": str(e)}
    else:
        result["mongo"] = {"error": "pymongo not installed"}

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json", **cors_headers()},
        "body": json.dumps(result, default=str),
    }
