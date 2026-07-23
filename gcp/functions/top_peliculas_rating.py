from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT title AS label,
         imdb_rating AS value,
         director AS director,
         release_year AS year
  FROM peliculas_imdb
  WHERE imdb_rating IS NOT NULL
  ORDER BY imdb_rating DESC
  LIMIT 10
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({
        "labels": [r["label"] for r in rows],
        "values": [float(r["value"]) for r in rows],
        "directors": [r["director"] for r in rows],
        "years": [r["year"] for r in rows],
    })
