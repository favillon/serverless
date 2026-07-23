# Deploy en Google Cloud (producción)

Migración de LocalStack → **Cloud Run functions (gen2)** + **Cloud SQL Postgres 16**.

## Decisiones de arquitectura

| Aspecto | Elección |
|---|---|
| Compute | Cloud Run functions gen2 (Python 3.12) — HTTP trigger, escalado a cero |
| Base de datos | Cloud SQL Postgres 16 (db-custom-1-3840) |
| Conexión a BD | Cloud SQL Python Connector + IP pública |
| Deploy | gcloud CLI + scripts bash |
| Frontend | Cloud Run + nginx (build multi-stage) |

## Prerrequisitos

- Python 3.12+
- [gcloud CLI](https://cloud.google.com/sdk/docs/install) logueado (`gcloud auth login`)
- Proyecto GCP con billing habilitado
- Datasets descargados en `dataset/` (ver `scripts/init.sh`)

## Setup inicial (una vez)

```bash
# 1. Crear proyecto
gcloud projects create serveless-fifa-imdb --name="Serveless FIFA+IMDb"
gcloud config set project serveless-fifa-imdb
gcloud beta billing accounts list
gcloud beta billing projects link serveless-fifa-imdb --billing-account=XXXXX

# 2. Habilitar APIs
gcloud services enable \
  runfunctions.googleapis.com \
  run.googleapis.com \
  sqladmin.googleapis.com \
  cloudsql.googleapis.com \
  storage.googleapis.com \
  iamcredentials.googleapis.com \
  artifactregistry.googleapis.com \
  cloudbuild.googleapis.com

# 3. Configurar variable región
gcloud config set run/region europe-west1
```

## Configurar entorno

```bash
cp gcp/.env.gcp.example gcp/.env.gcp
# Editar: PROJECT_ID, REGION, DB_PASSWORD, DB_ROOT_PASSWORD, SERVICE_ACCOUNT
nano gcp/.env.gcp
```

### Opcional: crear Service Account dedicada

```bash
gcloud iam service-accounts create serveless-functions \
  --display-name="Serveless Functions SA"

gcloud projects add-iam-policy-binding serveless-fifa-imdb \
  --member="serviceAccount:serveless-functions@serveless-fifa-imdb.iam.gserviceaccount.com" \
  --role="roles/cloudsql.client"

gcloud projects add-iam-policy-binding serveless-fifa-imdb \
  --member="serviceAccount:serveless-functions@serveless-fifa-imdb.iam.gserviceaccount.com" \
  --role="roles/run.invoker"
```

## Despliegue completo (un comando)

Levanta **todo** (BD + datos + 16 funciones + frontend):

```bash
source gcp/.env.gcp && ./gcp/up-all.sh
```

El script es **state-aware**:
- **Primera vez**: crea instancia Cloud SQL, carga datos (~5 min), deploys 16 funciones (~30 min), despliega frontend (~3 min). Total ~40 min.
- **Re-ejecución**: detecta que la instancia ya existe y está activa → salta la carga de datos (no duplica). Solo redeploya funciones (idempotente) y frontend.
- **Reanudación tras pausa** (instancia STOPPED): reactiva la instancia en ~2 min, datos intactos, no recarga. Luego sigue deploy.

## Comandos individuales

```bash
# Solo funciones
source gcp/.env.gcp && ./gcp/deploy-all.sh

# Una función
./gcp/deploy-function.sh top_goleadores

# Inicializar BD desde cero (instancia + tablas + datos)
./gcp/init-cloudsql.sh

# Regenerar .env.production desde URLs vivas
./gcp/gen-frontend-env.sh
```

El script `gen-frontend-env.sh` descubre las URLs de las 15 funciones de agregación vía
`gcloud functions describe` y escribe en `frontend/.env.production` automáticamente.
Se invoca solo o dentro de `up-all.sh` tras el deploy.

## Apagar / Encender (ahorro de costes)

El grueso del coste mensual es Cloud SQL (~$35/mes). Funciones y frontend escalan a
cero y cuestan $0 sin tráfico.

### Pausar (recomendado para ahorrar)

Detiene la instancia SQL. Los datos se conservan. Coste residual ~$3/mes (storage 20GB).

```bash
./gcp/down-all.sh                 # = --pause (default)
```

Para **reanudar** (~2 min, datos intactos):

```bash
source gcp/.env.gcp && ./gcp/up-all.sh
```

### Destruir completo (cero coste)

Borra functions + frontend + instancia SQL (pierde datos). $0/mes.

```bash
./gcp/down-all.sh --destroy       # requiere confirmación interactiva
./gcp/down-all.sh --destroy --include-data   # también borra bucket GCS + imágenes AR
```

Para **recrear** desde cero (~40 min):

```bash
source gcp/.env.gcp && ./gcp/up-all.sh
```

## Costes estimados

| Recurso | Corriendo | Pausado | Destruido |
|---|---|---|---|
| Cloud SQL db-custom-1-3840 | ~$35/mes | ~$3/mes (storage) | $0 |
| Cloud Run functions (16) | ~$0 (escala a cero) | ~$0 | $0 |
| Frontend (Cloud Run) | ~$0 (escala a cero) | ~$0 | $0 |
| GCS + AR | ~$0.10/mes | ~$0.10/mes | $0 (con --include-data) |
| **Total** | **~$35/mes** | **~$3.10/mes** | **$0** |

## Verificación

```bash
# Estado de la BD (conteos)
curl https://mi-funcion-gnrr6azgdq-ew.a.run.app/estado

# Agregación (ejemplo)
curl https://top-goleadores-gnrr6azgdq-ew.a.run.app/

# Frontend
curl https://frontend-178095482813.europe-west1.run.app/
```
