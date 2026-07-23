from common.http import options_response, json_response
from common.db import query_all, query_one

_SQL_JUGADORES_COUNT = "SELECT COUNT(*) FROM jugadores_fifa"
_SQL_PELICULAS_COUNT = "SELECT COUNT(*) FROM peliculas_imdb"
_SQL_PG_VERSION = "SELECT version()"


def _handle_estado():
    ver = query_one(_SQL_PG_VERSION)
    j_count = query_one(_SQL_JUGADORES_COUNT)
    p_count = query_one(_SQL_PELICULAS_COUNT)
    return json_response({
        "status": "connected",
        "version": ver[0],
        "jugadores": j_count[0],
        "peliculas": p_count[0],
    })


def _handle_jugadores(params):
    limit = min(int(params.get("limit", 20)), 100)
    offset = int(params.get("offset", 0))
    team = params.get("team")
    position = params.get("position")
    name = params.get("name")

    where, vals = [], []
    if team:
        where.append("team = %s"); vals.append(team)
    if position:
        where.append("position = %s"); vals.append(position)
    if name:
        where.append("player_name ILIKE %s"); vals.append(f"%{name}%")

    w = " WHERE " + " AND ".join(where) if where else ""
    cnt = query_one(f"SELECT COUNT(*) FROM jugadores_fifa{w}", vals)
    total = cnt[0]

    rows = query_all(
        f"""SELECT player_id, player_name, age, nationality, team, jersey_number,
                   position, club_name, market_value_eur, match_date, tournament_stage,
                   minutes_played, goals, assists
            FROM jugadores_fifa{w}
            ORDER BY player_name LIMIT %s OFFSET %s""",
        vals + [limit, offset],
    )
    return json_response({"total": total, "limit": limit, "offset": offset, "data": rows})


def handler(request):
    if request.method == "OPTIONS":
        return options_response()

    params = request.args or {}
    path = request.path.rstrip("/")

    if path in ("", "/estado"):
        return _handle_estado()
    elif path == "/jugadores":
        return _handle_jugadores(params)

    return json_response({"error": "ruta no encontrada"}, 404)
