#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/.env.gcp"
START_TS=$(date +%s)

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           Despliegue completo — serveless GCP               ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# ─── 1. Instancia Cloud SQL ───────────────────────────────────────
echo "=== 1/5 Instancia Cloud SQL ==="
INSTANCE_STATE=$(gcloud sql instances describe "$INSTANCE_ID" --project="$PROJECT_ID" --format="value(state)" 2>/dev/null || echo "NOT_EXISTS")

if [ "$INSTANCE_STATE" = "NOT_EXISTS" ]; then
  echo "  → Creando instancia y cargando datos (~5 min)..."
  "$DIR/init-cloudsql.sh"

elif [ "$INSTANCE_STATE" = "STOPPED" ]; then
  echo "  → Reactivando instancia detenida..."
  gcloud sql instances patch "$INSTANCE_ID" --project="$PROJECT_ID" --activation-policy=ALWAYS --quiet
  printf "  Esperando RUNNABLE..."
  while true; do
    state=$(gcloud sql instances describe "$INSTANCE_ID" --project="$PROJECT_ID" --format="value(state)")
    [ "$state" = "RUNNABLE" ] && break
    printf "."
    sleep 5
  done
  echo " lista! (datos intactos)"

elif [ "$INSTANCE_STATE" = "RUNNABLE" ]; then
  echo "  → Ya RUNNABLE (saltando)"

else
  echo "  Estado inesperado: $INSTANCE_STATE" >&2
  exit 1
fi

# ─── 2. Functions ─────────────────────────────────────────────────
echo ""
echo "=== 2/5 Cloud Functions (16) ==="
"$DIR/deploy-all.sh"

# ─── 3. Frontend env ──────────────────────────────────────────────
echo ""
echo "=== 3/5 frontend/.env.production ==="
"$DIR/gen-frontend-env.sh"

# ─── 4. Frontend deploy ──────────────────────────────────────────
echo ""
echo "=== 4/5 Frontend en Cloud Run ==="
gcloud run deploy frontend \
  --source="$DIR/../frontend" \
  --region="$REGION" \
  --project="$PROJECT_ID" \
  --allow-unauthenticated \
  --memory=256Mi \
  --min-instances=0 \
  --max-instances=5 \
  --timeout=30s \
  --quiet

# ─── 5. Resumen ──────────────────────────────────────────────────
echo ""
echo "=== 5/5 Resumen ==="
echo ""

FRONTEND_URL="https://frontend-$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)').$REGION.run.app"
echo "  Frontend:  $FRONTEND_URL"
echo "  SQL:       $INSTANCE_ID ($(gcloud sql instances describe "$INSTANCE_ID" --project="$PROJECT_ID" --format="value(state)"))"
echo ""

for name in mi_funcion top_goleadores goles_por_seleccion distribucion_posiciones xg_vs_goals distribucion_edad tarjetas_por_equipo jugadores_jovenes peliculas_por_decada top_directores peliculas_por_genero peliculas_por_pais top_peliculas_rating top_peliculas_recaudacion budget_vs_revenue peliculas_por_clasificacion; do
  url=$(gcloud functions describe "$name" --project="$PROJECT_ID" --region="$REGION" --format="value(serviceConfig.uri)" 2>/dev/null || echo "?")
  printf "  %-30s → %s\n" "$name" "$url"
done

ELAPSED=$(( $(date +%s) - START_TS ))
echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Hecho en ${ELAPSED}s. Frontend: $FRONTEND_URL  ║"
echo "╚══════════════════════════════════════════════════════════════╝"
