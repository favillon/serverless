from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT team AS label, SUM(yellow_cards) AS value
  FROM jugadores_fifa
  GROUP BY team
  ORDER BY value DESC
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({"labels": [r["label"] for r in rows], "values": [r["value"] for r in rows]})
