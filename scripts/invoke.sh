#!/bin/bash
set -euo pipefail

LAMBDA_NAME="${1:-mi_funcion}"
ROUTE="${2:-estado}"

FUNCTION_URL=$(awslocal lambda get-function-url-config \
  --function-name "$LAMBDA_NAME" \
  --qualifier "\$LATEST" \
  --query 'FunctionUrl' \
  --output text 2>/dev/null) || {
  echo "Error: no se pudo obtener Function URL. ¿Ejecutaste deploy.sh primero?" >&2
  exit 1
}

echo "=== GET ${FUNCTION_URL}${ROUTE} ==="
curl -s "${FUNCTION_URL}${ROUTE}" | python3 -m json.tool
