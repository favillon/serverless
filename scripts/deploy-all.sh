#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")/.." && pwd)"
LAMBDAS=(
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

echo "=== Deploying all lambdas ==="
for name in "${LAMBDAS[@]}"; do
  echo ""
  echo ">>> Deploying $name..."
  "$DIR/scripts/deploy.sh" "$name"
done

echo ""
echo "=== Resumen de Lambdas desplegadas ==="
echo "----------------------------------------"
for name in "${LAMBDAS[@]}"; do
  URL=$(awslocal lambda get-function-url-config --function-name "$name" --query 'FunctionUrl' --output text 2>/dev/null || echo "ERROR")
  printf "  %-25s → %s\n" "$name" "$URL"
done
echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Copia estas URLs a vite.config.ts (sección LAMBDA_TARGETS) ║"
echo "╚══════════════════════════════════════════════════════════════╝"
