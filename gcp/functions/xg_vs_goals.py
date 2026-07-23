from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT team AS label,
         AVG(expected_goals_xg) AS x,
         AVG(goals) AS y
  FROM jugadores_fifa
  GROUP BY team
  ORDER BY team
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({
        "labels": [r["label"] for r in rows],
        "x": [float(r["x"]) for r in rows],
        "y": [float(r["y"]) for r in rows],
    })
