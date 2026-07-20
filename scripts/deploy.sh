#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")/.." && pwd)"
LAMBDA_NAME="${1:-mi_funcion}"
FUNCTION_DIR="$DIR/lambdas/$LAMBDA_NAME"
PACKAGE_DIR="$FUNCTION_DIR/package"
ZIP_FILE="$DIR/scripts/function.zip"

echo "=== Deploying Lambda: $LAMBDA_NAME ==="

echo "[1/4] Instalando dependencias..."
pip3 install \
  --quiet \
  --target "$PACKAGE_DIR" \
  --no-cache-dir \
  -r "$FUNCTION_DIR/requirements.txt"

echo "[2/4] Empaquetando..."
cd "$FUNCTION_DIR"
zip -q -r "$ZIP_FILE" app.py -x "package/*"
cd "$PACKAGE_DIR"
zip -q -r "$ZIP_FILE" . -x "*/__pycache__/*"
cd "$DIR"

echo "[3/4] Creando role IAM..."
awslocal iam create-role \
  --role-name lambda-exec-role \
  --assume-role-policy-document file://scripts/trust-policy.json \
  2>/dev/null || true

awslocal iam put-role-policy \
  --role-name lambda-exec-role \
  --policy-name lambda-basic-policy \
  --policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Action":["logs:*","iam:*","ec2:*"],"Resource":"*"}]}' \
  2>/dev/null || true

ENV_VARS="Variables={ \
  PG_HOST=postgres,PG_PORT=5432,PG_USER=${PG_USER:-appuser},PG_PASSWORD=${PG_PASSWORD:-apppassword},PG_DB=${PG_DB:-appdb}, \
  MONGO_HOST=mongo,MONGO_PORT=27017,MONGO_USER=${MONGO_USER:-mongoadmin},MONGO_PASSWORD=${MONGO_PASSWORD:-mongopassword},MONGO_DB=${MONGO_DB:-appdb} \
}"

echo "[4/4] Creando/actualizando función Lambda..."
if awslocal lambda get-function --function-name "$LAMBDA_NAME" &>/dev/null; then
  awslocal lambda update-function-code \
    --function-name "$LAMBDA_NAME" \
    --zip-file fileb://"$ZIP_FILE"
  awslocal lambda update-function-configuration \
    --function-name "$LAMBDA_NAME" \
    --environment "$ENV_VARS" \
    --timeout 30
  echo "  -> Función actualizada"
else
  awslocal lambda create-function \
    --function-name "$LAMBDA_NAME" \
    --runtime python3.12 \
    --handler app.handler \
    --zip-file fileb://"$ZIP_FILE" \
    --role arn:aws:iam::000000000000:role/lambda-exec-role \
    --environment "$ENV_VARS" \
    --timeout 30
  echo "  -> Función creada"
fi

echo "[5/5] Configurando Function URL..."
echo "  Esperando función Active..."
while true; do
  STATE=$(awslocal lambda get-function --function-name "$LAMBDA_NAME" --query 'Configuration.State' --output text)
  [ "$STATE" = "Active" ] && break
  sleep 2
done

if ! awslocal lambda get-function-url-config --function-name "$LAMBDA_NAME" &>/dev/null; then
  awslocal lambda create-function-url-config \
    --function-name "$LAMBDA_NAME" \
    --auth-type NONE \
    --cors '{"AllowOrigins":["*"],"AllowMethods":["GET","POST","OPTIONS"],"AllowHeaders":["Content-Type"]}'
  echo "  -> Function URL creada"
else
  echo "  -> Function URL ya existe"
fi

FUNCTION_URL=$(awslocal lambda get-function-url-config \
  --function-name "$LAMBDA_NAME" \
  --query 'FunctionUrl' \
  --output text)

echo ""
echo "=== $LAMBDA_NAME deployado ==="
echo "  $LAMBDA_NAME → $FUNCTION_URL"
