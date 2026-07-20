#!/bin/bash
set -euo pipefail

DIR="$(cd "$(dirname "$0")/.." && pwd)"
DATASET_DIR="$DIR/dataset"
FIFA_CSV="$DATASET_DIR/fifa_world_cup_2026_player_performance.csv"
IMDB_ZIP="$DATASET_DIR/imdb-movies-dataset-real.zip"
IMDB_CSV="$DATASET_DIR/imdb_movies_dataset_real_1.csv"

###############################################################################
# 1. FIFA World Cup 2026
###############################################################################

echo "=== Inicializando datos FIFA 2026 ==="

if [ ! -f "$FIFA_CSV" ]; then
  echo "Descargando dataset FIFA..."
  curl -L https://www.kaggle.com/api/v1/datasets/download/rauffauzanrambe/fifa-world-cup-2026-player-performance-dataset \
    -o "$DATASET_DIR/fifa-world-cup-2026-player-performance-dataset.zip"
  echo "Descomprimiendo..."
  unzip -o "$DATASET_DIR/fifa-world-cup-2026-player-performance-dataset.zip" -d "$DATASET_DIR"
fi

echo "Creando tabla jugadores_fifa en Postgres..."
docker exec -i serveless-postgres psql -U appuser -d appdb <<-EOSQL
CREATE TABLE IF NOT EXISTS jugadores_fifa (
  player_id TEXT,
  player_name TEXT,
  age INTEGER,
  nationality TEXT,
  team TEXT,
  jersey_number INTEGER,
  position TEXT,
  height_cm INTEGER,
  weight_kg INTEGER,
  preferred_foot TEXT,
  club_name TEXT,
  market_value_eur INTEGER,
  match_id TEXT,
  match_date DATE,
  stadium TEXT,
  city TEXT,
  opponent_team TEXT,
  tournament_stage TEXT,
  match_result TEXT,
  goals_team INTEGER,
  goals_opponent INTEGER,
  minutes_played INTEGER,
  goals INTEGER,
  assists INTEGER,
  shots INTEGER,
  shots_on_target INTEGER,
  expected_goals_xg NUMERIC,
  expected_assists_xa NUMERIC,
  key_passes INTEGER,
  successful_passes INTEGER,
  total_passes INTEGER,
  pass_accuracy NUMERIC,
  dribbles_attempted INTEGER,
  successful_dribbles INTEGER,
  crosses INTEGER,
  successful_crosses INTEGER,
  tackles INTEGER,
  interceptions INTEGER,
  clearances INTEGER,
  blocks INTEGER,
  aerial_duels_won INTEGER,
  aerial_duels_lost INTEGER,
  recoveries INTEGER,
  defensive_actions INTEGER,
  fouls_committed INTEGER,
  fouls_suffered INTEGER,
  yellow_cards INTEGER,
  red_cards INTEGER,
  offsides INTEGER,
  saves INTEGER,
  save_percentage NUMERIC,
  punches INTEGER,
  clean_sheet INTEGER,
  goals_conceded INTEGER,
  penalty_saves INTEGER,
  distance_covered_km NUMERIC,
  sprint_distance_km NUMERIC,
  top_speed_kmh NUMERIC,
  accelerations INTEGER,
  decelerations INTEGER,
  stamina_score NUMERIC,
  player_rating NUMERIC,
  performance_score NUMERIC,
  offensive_contribution NUMERIC,
  defensive_contribution NUMERIC,
  possession_impact NUMERIC,
  pressure_resistance NUMERIC,
  creativity_score NUMERIC,
  consistency_score NUMERIC,
  clutch_performance_score NUMERIC,
  total_goals_tournament INTEGER,
  total_assists_tournament INTEGER,
  total_minutes_tournament INTEGER,
  player_of_match_awards INTEGER,
  tournament_rating NUMERIC
);
TRUNCATE TABLE jugadores_fifa;
EOSQL

echo "Cargando ~54k registros en Postgres..."
docker exec -i serveless-postgres psql -U appuser -d appdb -c "\copy jugadores_fifa FROM '/dataset/fifa_world_cup_2026_player_performance.csv' DELIMITER ',' CSV HEADER;"

echo "Cargando ~54k registros en Mongo..."
docker exec -i serveless-mongo mongoimport \
  --uri "mongodb://mongoadmin:mongopassword@localhost:27017/appdb?authSource=admin" \
  --collection jugadores \
  --type csv \
  --headerline \
  --drop < "$FIFA_CSV"

echo ""
echo "=== FIFA listo ==="

###############################################################################
# 2. IMDb Movies Dataset
###############################################################################

echo ""
echo "=== Inicializando datos IMDb ==="

if [ ! -f "$IMDB_CSV" ]; then
  echo "Descargando dataset IMDb..."
  curl -L https://www.kaggle.com/api/v1/datasets/download/mrameshpandi/imdb-movies-dataset-real \
    -o "$IMDB_ZIP"
  echo "Descomprimiendo..."
  unzip -o "$IMDB_ZIP" -d "$DATASET_DIR"
fi

echo "Creando tabla peliculas_imdb en Postgres..."
docker exec -i serveless-postgres psql -U appuser -d appdb <<-EOSQL
CREATE TABLE IF NOT EXISTS peliculas_imdb (
  movie_id TEXT,
  title TEXT,
  original_title TEXT,
  release_year INTEGER,
  release_date DATE,
  runtime_minutes INTEGER,
  genre TEXT,
  sub_genre TEXT,
  director TEXT,
  writers TEXT,
  main_cast TEXT,
  language TEXT,
  country TEXT,
  production_company TEXT,
  budget_usd BIGINT,
  revenue_usd BIGINT,
  vote_average NUMERIC,
  vote_count INTEGER,
  popularity NUMERIC,
  imdb_rating NUMERIC,
  imdb_votes INTEGER,
  metascore INTEGER,
  certificate TEXT,
  keywords TEXT,
  overview TEXT,
  poster_url TEXT,
  trailer_url TEXT,
  awards TEXT,
  box_office TEXT,
  status TEXT,
  collection_name TEXT,
  franchise TEXT,
  filming_locations TEXT,
  aspect_ratio TEXT,
  sound_mix TEXT,
  color_type TEXT,
  streaming_platform TEXT,
  rotten_tomatoes_score NUMERIC,
  metacritic_score NUMERIC,
  tomatometer NUMERIC,
  audience_score NUMERIC,
  created_at TEXT,
  updated_at TEXT
);
TRUNCATE TABLE peliculas_imdb;
EOSQL

echo "Cargando ~276 registros en Postgres..."
docker exec -i serveless-postgres psql -U appuser -d appdb -c "\copy peliculas_imdb FROM '/dataset/imdb_movies_dataset_real_1.csv' DELIMITER ',' CSV HEADER;"

echo "Cargando ~276 registros en Mongo..."
docker exec -i serveless-mongo mongoimport \
  --uri "mongodb://mongoadmin:mongopassword@localhost:27017/appdb?authSource=admin" \
  --collection peliculas \
  --type csv \
  --headerline \
  --drop < "$IMDB_CSV"

echo ""
echo "=== IMDb listo ==="

###############################################################################
# Fin
###############################################################################

echo ""
echo "========================================"
echo "Inicialización completa"
echo "  Postgres: jugadores_fifa + peliculas_imdb"
echo "  Mongo:    jugadores + peliculas"
echo "========================================"
