#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DIR/.env.gcp"

MODE="${1:---pause}"
INCLUDE_DATA="${2:-}"

show_usage() {
  echo "Uso: $0 [--pause|--destroy] [--include-data]"
  echo ""
  echo "  --pause          (default) Detiene BD. Functions/frontend se quedan (cuestan \$0 sin tráfico)."
  echo "                   Coste residual: ~\$3/mes (storage 20GB SSD)."
  echo "                   Reactivar: ./up-all.sh (~2 min, datos intactos)."
  echo ""
  echo "  --destroy        Borra 16 functions + frontend + instancia SQL + datos."
  echo "                   Coste: \$0."
  echo "                   Recrear: ./up-all.sh (~40 min, recarga datos desde CSVs)."
  echo ""
  echo "  --include-data   (solo con --destroy) También borra bucket GCS y repos AR."
  exit 1
}

FUNCTIONS_ALL=(
  mi_funcion
  top_goleadores
  goles_por_seleccion
  distribucion_posiciones
  xg_vs_goals
  distribucion_edad
  tarjetas_por_equipo
  jugadores_jovenes
  peliculas_por_decada
  top_directores
  peliculas_por_genero
  peliculas_por_pais
  top_peliculas_rating
  top_peliculas_recaudacion
  budget_vs_revenue
  peliculas_por_clasificacion
)

case "$MODE" in
  --pause)
    echo "=== Modo PAUSA ==="
    echo ""
    echo "Deteniendo instancia Cloud SQL (datos intactos)..."
    gcloud sql instances patch "$INSTANCE_ID" --project="$PROJECT_ID" --activation-policy=NEVER --quiet
    echo "  ✓ Instancia detenida."
    echo ""
    echo "Functions + frontend se mantienen (no cuestan sin tráfico)."
    echo ""
    echo "Coste residual:"
    echo "  Cloud SQL storage (20GB SSD): ~\$3/mes"
    echo "  GCS + AR:                  ~\$0.10/mes"
    echo "  Total:                    ~\$3.10/mes"
    echo ""
    echo "Reactivar: ./up-all.sh (~2 min, todo vuelve igual)"
    ;;

  --destroy)
    echo ""
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║           ATENCIÓN: Destrucción completa                    ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo ""
    echo "Se eliminará:"
    echo "  - 16 Cloud Functions"
    echo "  - Frontend (Cloud Run service)"
    echo "  - Instancia Cloud SQL ($INSTANCE_ID) ← BORRA TODOS LOS DATOS"
    if [ "$INCLUDE_DATA" = "--include-data" ]; then
      echo "  - Bucket GCS: $GCS_BUCKET"
      echo "  - Repos Artifact Registry (cloud-run-source-deploy, gcf-artifacts)"
    fi
    echo ""
    read -r -p "Escribe 'destroy' para confirmar: " CONFIRM
    if [ "$CONFIRM" != "destroy" ]; then
      echo "Cancelado."
      exit 0
    fi

    # ── Functions ──
    echo ""
    echo "Borrando Cloud Functions..."
    for name in "${FUNCTIONS_ALL[@]}"; do
      echo -n "  $name..."
      if gcloud functions describe "$name" --region="$REGION" --project="$PROJECT_ID" &>/dev/null 2>&1; then
        gcloud functions delete "$name" --region="$REGION" --project="$PROJECT_ID" --quiet
        echo " ✓"
      else
        echo " (no existe)"
      fi
    done

    # ── Frontend ──
    echo ""
    echo "Borrando frontend..."
    if gcloud run services describe frontend --region="$REGION" --project="$PROJECT_ID" &>/dev/null 2>&1; then
      gcloud run services delete frontend --region="$REGION" --project="$PROJECT_ID" --quiet
      echo "  ✓ Frontend eliminado"
    else
      echo "  (no existe)"
    fi

    # ── SQL instance ──
    echo ""
    echo "Borrando instancia Cloud SQL..."
    if gcloud sql instances describe "$INSTANCE_ID" --project="$PROJECT_ID" &>/dev/null 2>&1; then
      gcloud sql instances delete "$INSTANCE_ID" --project="$PROJECT_ID" --quiet
      echo "  ✓ Instancia eliminada"
    else
      echo "  (no existe)"
    fi

    # ── (opcional) GCS + AR ──
    if [ "$INCLUDE_DATA" = "--include-data" ]; then
      echo ""
      echo "Borrando bucket GCS..."
      if gcloud storage buckets describe "gs://$GCS_BUCKET" --project="$PROJECT_ID" &>/dev/null 2>&1; then
        gcloud storage rm --recursive "gs://$GCS_BUCKET" --quiet
        echo "  ✓ Bucket eliminado"
      else
        echo "  (no existe)"
      fi

      echo ""
      echo "Borrando repos Artifact Registry..."
      for repo in cloud-run-source-deploy gcf-artifacts; do
        if gcloud artifacts repositories describe "$repo" --location="$REGION" --project="$PROJECT_ID" &>/dev/null 2>&1; then
          gcloud artifacts repositories delete "$repo" --location="$REGION" --project="$PROJECT_ID" --quiet
          echo "  ✓ $repo eliminado"
        else
          echo "  $repo (no existe)"
        fi
      done
    fi

    echo ""
    echo "=== Destrucción completa ==="
    echo "Coste mensual: \$0"
    echo "Para recrear: ./up-all.sh (~40 min, recarga datos desde CSVs)"
    ;;

  *)
    show_usage
    ;;
esac
