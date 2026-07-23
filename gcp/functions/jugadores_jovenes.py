from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT player_name AS label, age AS value, team, position, nationality
  FROM jugadores_fifa
  ORDER BY age ASC
  LIMIT 20
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({
        "labels": [r["label"] for r in rows],
        "values": [r["value"] for r in rows],
        "teams": [r["team"] for r in rows],
        "positions": [r["position"] for r in rows],
        "nationalities": [r["nationality"] for r in rows],
    })
