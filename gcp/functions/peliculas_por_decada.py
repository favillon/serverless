from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT ((release_year / 10) * 10)::TEXT || 's' AS label,
         COUNT(*) AS value
  FROM peliculas_imdb
  WHERE release_year IS NOT NULL
  GROUP BY (release_year / 10) * 10
  ORDER BY (release_year / 10) * 10
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({"labels": [r["label"] for r in rows], "values": [r["value"] for r in rows]})
