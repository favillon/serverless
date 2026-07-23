#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/.env.gcp"

DATASET_DIR="$DIR/../dataset"

# 1) Crear instancia Cloud SQL (idempotente)
echo "=== Creando instancia Cloud SQL (si no existe) ==="
if ! gcloud sql instances describe "$INSTANCE_ID" --project="$PROJECT_ID" &>/dev/null; then
  gcloud sql instances create "$INSTANCE_ID" \
    --project="$PROJECT_ID" \
    --database-version=POSTGRES_16 \
    --edition=enterprise \
    --tier=db-custom-1-3840 \
    --region="$REGION" \
    --root-password="$DB_ROOT_PASSWORD" \
    --availability-type=zonal \
    --storage-size=20GB \
    --storage-type=SSD \
    --assign-ip
else
  echo "  Instancia $INSTANCE_ID ya existe"
fi

# 2) Crear base de datos y usuario
echo "=== Creando base de datos y usuario ==="
gcloud sql databases create "$DB_NAME" --instance="$INSTANCE_ID" --project="$PROJECT_ID" 2>/dev/null || true
if ! gcloud sql users list --instance="$INSTANCE_ID" --format="value(name)" | grep -q "^$DB_USER$"; then
  gcloud sql users create "$DB_USER" --password="$DB_PASSWORD" --instance="$INSTANCE_ID" --project="$PROJECT_ID"
else
  gcloud sql users set-password "$DB_USER" --password="$DB_PASSWORD" --instance="$INSTANCE_ID" --project="$PROJECT_ID"
fi

# 3) Service Account + IAM para Cloud Run functions
echo "=== Configurando Service Account ==="
if ! gcloud iam service-accounts describe "$SERVICE_ACCOUNT" --project="$PROJECT_ID" &>/dev/null; then
  gcloud iam service-accounts create "$(echo "$SERVICE_ACCOUNT" | cut -d@ -f1)" \
    --project="$PROJECT_ID" \
    --display-name="Serveless Functions SA"
fi
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SERVICE_ACCOUNT" \
  --role="roles/cloudsql.client" \
  --condition=None --quiet 2>/dev/null || true
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:$SERVICE_ACCOUNT" \
  --role="roles/run.invoker" \
  --condition=None --quiet 2>/dev/null || true

# 4) Subir CSVs a Cloud Storage
echo "=== Subiendo datasets a GCS ==="
BUCKET="gs://$GCS_BUCKET"
if ! gcloud storage buckets describe "$BUCKET" &>/dev/null; then
  gcloud storage buckets create "$BUCKET" \
    --project="$PROJECT_ID" \
    --location="$REGION" \
    --uniform-bucket-level-access
fi
gcloud storage cp "$DATASET_DIR/fifa_world_cup_2026_player_performance.csv" "$BUCKET/" || echo "  WARN: no se encontró CSV FIFA, descárgalo primero con scripts/init.sh"
gcloud storage cp "$DATASET_DIR/imdb_movies_dataset_real_1.csv" "$BUCKET/" || echo "  WARN: no se encontró CSV IMDb, descárgalo primero con scripts/init.sh"

# Otorgar permisos de lectura a Cloud SQL SA en el bucket
echo "=== Otorgando permisos a Cloud SQL SA sobre el bucket ==="
CLOUD_SQL_SA=$(gcloud sql instances describe "$INSTANCE_ID" --project="$PROJECT_ID" --format="value(serviceAccountEmailAddress)")
gcloud storage buckets add-iam-policy-binding "$BUCKET" --member="serviceAccount:$CLOUD_SQL_SA" --role="roles/storage.objectViewer" --quiet 2>/dev/null || echo "  Permiso ya otorgado o error (puedes ignorar si ya existe)"

# 5) Crear tablas y cargar datos
echo "=== Creando tablas y cargando datos ==="

echo "Subiendo schema SQL a GCS..."
gcloud storage cp "$DIR/schema/init.sql" "$BUCKET/"

echo "Creando tablas desde init.sql..."
gcloud sql import sql "$INSTANCE_ID" "$BUCKET/init.sql" \
  --project="$PROJECT_ID" \
  --database="$DB_NAME" \
  --quiet || echo "  Tablas ya existen o hubo error"

echo "Generando CSVs sin cabecera (gcloud sql import csv no salta headers)..."
tail -n +2 "$DATASET_DIR/fifa_world_cup_2026_player_performance.csv" > /tmp/fifa_noheader.csv
tail -n +2 "$DATASET_DIR/imdb_movies_dataset_real_1.csv" > /tmp/imdb_noheader.csv
gcloud storage cp /tmp/fifa_noheader.csv "$BUCKET/fifa_noheader.csv"
gcloud storage cp /tmp/imdb_noheader.csv "$BUCKET/imdb_noheader.csv"

echo "Cargando datos FIFA..."
gcloud sql import csv "$INSTANCE_ID" "$BUCKET/fifa_noheader.csv" \
  --project="$PROJECT_ID" \
  --database="$DB_NAME" \
  --table=jugadores_fifa \
  --quiet || echo "  gcloud import CSV falló — instala cloud-sql-proxy y haz el \copy manual"

echo "Cargando datos IMDb..."
gcloud sql import csv "$INSTANCE_ID" "$BUCKET/imdb_noheader.csv" \
  --project="$PROJECT_ID" \
  --database="$DB_NAME" \
  --table=peliculas_imdb \
  --quiet || echo "  gcloud import CSV falló — instala cloud-sql-proxy y haz el \copy manual"

# Dar permisos al usuario $DB_USER via SQL import
echo "Otorgando permisos a $DB_USER..."
GRANT_SQL="/tmp/grant-${DB_USER}.sql"
cat > "$GRANT_SQL" <<-EOF
	GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO "${DB_USER}";
	GRANT USAGE ON SCHEMA public TO "${DB_USER}";
EOF
gcloud storage cp "$GRANT_SQL" "$BUCKET/grant.sql"
gcloud sql import sql "$INSTANCE_ID" "$BUCKET/grant.sql" \
  --project="$PROJECT_ID" \
  --database="$DB_NAME" \
  --quiet || echo "  Grant falló; hazlo manual: gcloud sql connect ..."
rm -f "$GRANT_SQL"

echo ""
echo "=== Inicialización completada ==="
echo "  Instancia: $INSTANCE_ID"
echo "  BD: $DB_NAME"
echo "  Tablas: jugadores_fifa, peliculas_imdb"
