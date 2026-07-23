from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT director AS label, COUNT(*) AS value
  FROM peliculas_imdb
  WHERE director IS NOT NULL AND director != ''
  GROUP BY director
  ORDER BY value DESC
  LIMIT 10
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({"labels": [r["label"] for r in rows], "values": [r["value"] for r in rows]})
