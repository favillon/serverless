from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT player_name AS label, SUM(goals) AS value
  FROM jugadores_fifa
  GROUP BY player_name
  ORDER BY value DESC
  LIMIT 10
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({"labels": [r["label"] for r in rows], "values": [r["value"] for r in rows]})
