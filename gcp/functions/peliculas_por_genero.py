from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT genre AS label, COUNT(*) AS value
  FROM peliculas_imdb
  WHERE genre IS NOT NULL AND genre != ''
  GROUP BY genre
  ORDER BY value DESC
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({"labels": [r["label"] for r in rows], "values": [r["value"] for r in rows]})
