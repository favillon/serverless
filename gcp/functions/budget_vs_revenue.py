from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT title AS label,
         budget_usd AS x,
         revenue_usd AS y,
         director AS director,
         release_year AS year
  FROM peliculas_imdb
  WHERE budget_usd IS NOT NULL AND revenue_usd IS NOT NULL
  ORDER BY revenue_usd DESC
  LIMIT 20
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({
        "labels": [r["label"] for r in rows],
        "x": [int(r["x"]) for r in rows],
        "y": [int(r["y"]) for r in rows],
        "directors": [r["director"] for r in rows],
        "years": [r["year"] for r in rows],
    })
