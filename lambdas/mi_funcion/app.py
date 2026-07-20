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


def fetch_one(conn, sql, params=None):
    cur = conn.cursor()
    if params:
        cur.execute(sql, params)
    else:
        cur.execute(sql)
    row = cur.fetchone()
    cur.close()
    return row


def handle_status():
    result = {}
    if PG_AVAILABLE:
        try:
            conn = get_pg()
            row = fetch_one(conn, "SELECT version()")
            cnt = fetch_one(conn, "SELECT COUNT(*) FROM jugadores_fifa")
            conn.close()
            result["postgres"] = {"status": "connected", "version": row[0], "jugadores": cnt[0]}
        except Exception as e:
            result["postgres"] = {"status": "error", "message": str(e)}
    else:
        result["postgres"] = {"status": "skipped", "reason": "pg8000 not installed"}

    if MONGO_AVAILABLE:
        try:
            client, db = get_mongo()
            info = db.command("serverStatus")
            cnt = db.jugadores.count_documents({})
            result["mongo"] = {"status": "connected", "version": info.get("version"), "jugadores": cnt}
            client.close()
        except Exception as e:
            result["mongo"] = {"status": "error", "message": str(e)}
    else:
        result["mongo"] = {"status": "skipped", "reason": "pymongo not installed"}

    return result


def handle_jugadores(params):
    if not PG_AVAILABLE:
        return {"error": "pg8000 not installed"}

    limit = min(int(params.get("limit", 20)), 100)
    offset = int(params.get("offset", 0))
    team = params.get("team")
    position = params.get("position")
    name = params.get("name")

    where = []
    vals = []
    if team:
        where.append("team = %s"); vals.append(team)
    if position:
        where.append("position = %s"); vals.append(position)
    if name:
        where.append("player_name ILIKE %s"); vals.append(f"%{name}%")

    where_sql = " WHERE " + " AND ".join(where) if where else ""

    conn = get_pg()
    cnt = fetch_one(conn, f"SELECT COUNT(*) FROM jugadores_fifa{where_sql}", vals)
    total = cnt[0]

    query = f"""
        SELECT player_id, player_name, age, nationality, team, jersey_number,
               position, club_name, market_value_eur, match_date, tournament_stage,
               minutes_played, goals, assists
        FROM jugadores_fifa{where_sql}
        ORDER BY player_name LIMIT %s OFFSET %s
    """
    rows = fetch_all(conn, query, vals + [limit, offset])
    conn.close()

    return {"total": total, "limit": limit, "offset": offset, "data": rows}


def handle_jugadores_mongo(params):
    if not MONGO_AVAILABLE:
        return {"error": "pymongo not installed"}

    limit = min(int(params.get("limit", 20)), 100)
    offset = int(params.get("offset", 0))
    team = params.get("team")
    position = params.get("position")

    query = {}
    if team:
        query["team"] = team
    if position:
        query["position"] = position

    client, db = get_mongo()
    total = db.jugadores.count_documents(query)
    projection = {
        "_id": 0, "player_id": 1, "player_name": 1, "age": 1,
        "nationality": 1, "team": 1, "jersey_number": 1, "position": 1,
        "club_name": 1, "market_value_eur": 1, "tournament_stage": 1,
    }
    docs = list(db.jugadores.find(query, projection).skip(offset).limit(limit))
    client.close()

    return {"total": total, "limit": limit, "offset": offset, "data": docs}


def handler(event, context):
    method = event.get("requestContext", {}).get("http", {}).get("method", "GET")
    path = event.get("rawPath", "/")
    params = event.get("queryStringParameters") or {}

    if method == "OPTIONS":
        return {"statusCode": 204, "headers": cors_headers(), "body": ""}

    match path:
        case "/estado" | "/":
            data = handle_status()
        case "/jugadores":
            data = handle_jugadores(params)
        case "/jugadores-mongo":
            data = handle_jugadores_mongo(params)
        case _:
            return {
                "statusCode": 404,
                "headers": {"Content-Type": "application/json", **cors_headers()},
                "body": json.dumps({"error": "ruta no encontrada"}),
            }

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json", **cors_headers()},
        "body": json.dumps(data, default=str),
    }
