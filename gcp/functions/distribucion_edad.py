from common.http import options_response, json_response
from common.db import query_all

_SQL = """
  SELECT
    CASE
      WHEN age < 20 THEN '<20'
      WHEN age BETWEEN 20 AND 24 THEN '20-24'
      WHEN age BETWEEN 25 AND 29 THEN '25-29'
      WHEN age BETWEEN 30 AND 34 THEN '30-34'
      WHEN age BETWEEN 35 AND 39 THEN '35-39'
      ELSE '40+'
    END AS label,
    COUNT(*) AS value
  FROM jugadores_fifa
  GROUP BY label
  ORDER BY MIN(age)
"""


def handler(request):
    if request.method == "OPTIONS":
        return options_response()
    rows = query_all(_SQL)
    return json_response({"labels": [r["label"] for r in rows], "values": [r["value"] for r in rows]})
