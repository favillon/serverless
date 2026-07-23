#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"

source "$DIR/.env.gcp"

FUNCTIONS=(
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

echo "=== Deploying all Cloud Run functions ==="
for name in "${FUNCTIONS[@]}"; do
  echo ""
  echo ">>> Deploying $name..."
  "$DIR/deploy-function.sh" "$name"
done

echo ""
echo "=== Resumen de funciones desplegadas ==="
echo "----------------------------------------"
for name in "${FUNCTIONS[@]}"; do
  URL=$(gcloud functions describe "$name" --region="$REGION" --format="value(serviceConfig.uri)" 2>/dev/null || \
        gcloud functions describe "$name" --region="$REGION" --format="value(url)" 2>/dev/null || echo "ERROR")
  printf "  %-25s → %s\n" "$name" "$URL"
done
echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Copia estas URLs a frontend/vite.config.gcp.ts             ║"
echo "╚══════════════════════════════════════════════════════════════╝"
