# Proyecto Serverless — IMDb Movies / FIFA World Cup 2026

LocalStack (Lambda) + Postgres 16 + Mongo 7 para exponer datos del dataset
FIFA World Cup 2026 vía Lambda con Function URL.

Incluye **frontend Vue 3 + shadcn-vue + ECharts** con panel de gráficas.

## Ejecutar

```bash
docker compose up -d                    # levanta todo
source .env && ./scripts/init.sh        # carga datos (1ra vez o para recargar)
source .env && ./scripts/deploy-all.sh  # deploy de todas las Lambdas + imprime URLs
```

> Cada `docker compose down -v` cambia las Function URLs. Vuelve a correr `./scripts/deploy-all.sh`.

## Endpoints — Datos

| Ruta | Params | Descripción |
|---|---|---|
| `GET /estado` | — | Conexión + conteo de PG y Mongo |
| `GET /jugadores` | `limit`, `offset`, `team`, `position`, `name` | Datos desde Postgres (54.600) |
| `GET /jugadores-mongo` | `limit`, `offset`, `team`, `position` | Datos desde Mongo (54.600) |

## Endpoints — Agregaciones (Dashboard)

Cada ruta responde `{ "postgres": {...}, "mongo": {...} }` en el mismo formato,
CORS abierto. Son **6 Lambdas independientes**, cada una con su propia Function URL.

| Lambda | Descripción | Output shape |
|---|---|---|
| `top_goleadores` | Top 10 jugadores por goles | `{ labels, values }` |
| `goles_por_seleccion` | Goles totales por selección | `{ labels, values }` |
| `distribucion_posiciones` | Cantidad de jugadores por posición | `{ labels, values }` |
| `xg_vs_goals` | xG promedio vs goles promedio por equipo | `{ labels, x, y }` |
| `distribucion_edad` | Distribución de edades por rango | `{ labels, values }` |
| `tarjetas_por_equipo` | Tarjetas amarillas totales por selección | `{ labels, values }` |

### IMDb Movies — 8 Lambdas (sección Películas)

| Lambda | Descripción | Output shape |
|---|---|---|
| `peliculas_por_decada` | Películas por década | `{ labels, values }` bar |
| `top_directores` | Top 10 directores con más películas | `{ labels, values }` bar |
| `peliculas_por_genero` | Distribución por género | `{ labels, values }` donut |
| `peliculas_por_pais` | Distribución por país | `{ labels, values }` donut |
| `top_peliculas_rating` | Top 10 películas por IMDb rating | `{ labels, values, directors, years }` bar |
| `top_peliculas_recaudacion` | Top 10 películas por recaudación | `{ labels, values, directors, years }` bar |
| `budget_vs_revenue` | Presupuesto vs recaudación (escala log) | `{ labels, x, y, directors, years }` scatter |
| `peliculas_por_clasificacion` | Distribución por clasificación | `{ labels, values }` donut |

### Obtener las URLs

```bash
source .env && ./scripts/deploy-all.sh
```

Al final imprime la URL de cada lambda. Copia las 6 URLs a `frontend/vite.config.ts`
(sección `LAMBDA_TARGETS`), reemplazando las existentes.

> **Importante:** cada `docker compose down -v` cambia las Function URLs.
> Hay que actualizar `vite.config.ts` y reiniciar `pnpm dev`.

## Frontend — Dashboard

```bash
cd frontend
cp .env.example .env
# pegar las 6 Function URLs en vite.config.ts sección LAMBDA_TARGETS
pnpm install
pnpm dev
```

Abre `http://localhost:5173`. Incluye:
- Dos secciones conmutables: **Fútbol** (7 cards) y **Películas** (8 cards)
- Toggle global Postgres / Mongo
- Modo oscuro

> Vite usa dev proxy para evitar un bug de CORS en LocalStack Function URLs:
> el navegador envía los headers `Origin` y `Referer` que LocalStack rechaza con 403.
> El proxy los remueve antes de reenviar a LocalStack.
> Si las URLs de las Lambdas cambian, se actualizan en `vite.config.ts` (no en `.env`).

## Cómo agregar más gráficas

### 1. Crear la Lambda

Crear `lambdas/<nombre>/app.py` copiando el template de `lambdas/top_goleadores/app.py`
y cambiando solo las funciones `agg_postgres()` y `agg_mongo()` con tu consulta SQL y
pipeline Mongo. El `handler()`, helpers de conexión y CORS se mantienen igual.

```bash
mkdir lambdas/mi_nueva_consulta
cp lambdas/top_goleadores/app.py lambdas/mi_nueva_consulta/app.py
cp lambdas/top_goleadores/requirements.txt lambdas/mi_nueva_consulta/requirements.txt
# editar app.py: cambiar solo agg_postgres y agg_mongo
```

La función debe devolver `{"labels": [...], "values": [...]}` (o `x`/`y` para scatter).

### 2. Deployar

Agregar el nombre a `scripts/deploy-all.sh` y deployar:

```bash
# en scripts/deploy-all.sh, agregar al array LAMBDAS
source .env && ./scripts/deploy.sh mi_nueva_consulta
```

Copiar la Function URL que imprime.

### 3. Conectar en frontend (3 archivos)

**`vite.config.ts`** — agregar proxy:
```ts
  '/api/mi-nueva-consulta':
    'http://<FUNCTION_URL_SIN_TRAILING_SLASH>',
```

**`.env`** — agregar variable:
```
VITE_API_MI_NUEVA_CONSULTA=/api/mi-nueva-consulta
```

**`src/lib/api.ts`** — agregar función:
```ts
  miNuevaConsulta: () => fetchSeries(apiUrl('VITE_API_MI_NUEVA_CONSULTA')),
```

### 4. Agregar la card en el Dashboard

En `src/views/Dashboard.vue`:

**Script** (junto a los otros):
```ts
const miCard = useFifaChart((_ds) => api.miNuevaConsulta(), datasource)
const miCardSeries = computed(() => extractSeries(miCard.data.value, datasource.value))
```

**Template** (dentro de `<DashboardGrid>`):
```vue
<DashboardCard
  title="Título de la gráfica"
  description="Descripción breve"
  :datasource="datasource"
  :loading="miCard.loading.value"
  :error="miCard.error.value"
>
  <BarChart
    v-if="miCardSeries"
    :labels="miCardSeries.labels"
    :values="miCardSeries.values!"
    horizontal
    color="#<hash>"
  />
</DashboardCard>
```

Tipos de chart disponibles:
- `BarChart` — barras verticales u horizontales (`:horizontal="true"`)
- `DonutChart` — gráfico de donut (`labels` + `values`)
- `ScatterChart` — dispersión (`labels` + `x` + `y`)

### 5. Reiniciar

```bash
kill $(lsof -ti:5173) 2>/dev/null   # mata dev server
cd frontend && pnpm dev             # arranca con los cambios
```

Hard refresh (Cmd+Shift+R) en el navegador.

### Probar con curl (agregaciones)

```bash
curl -s "<FURL_TOP_GOLEADORES>" | python3 -m json.tool
curl -s "<FURL_GOLES_SELECCION>" | python3 -m json.tool
# etc.
```

## Consumir desde Vue

```js
const API = 'http://t1ww96y059gv229hnd8h4rcqjbsog5g2.lambda-url.us-east-1.localhost.localstack.cloud:4566'

async function getJugadores({ team = '', limit = 20 } = {}) {
  const params = new URLSearchParams({ limit, ...(team && { team }) })
  const res = await fetch(`${API}/jugadores?${params}`)
  return res.json()  // { total, limit, offset, data: [...] }
}
```

Todas las rutas responden `application/json` con CORS abierto (`*`), incluyendo
`OPTIONS` preflight.

## Comandos útiles

| Comando | Qué hace |
|---|---|
| `docker compose up -d` | Levanta servicios |
| `docker compose down` | Detiene (datos persisten) |
| `docker compose down -v` | Detiene y borra datos |
| `source .env && ./scripts/init.sh` | Carga/reinicia datos en PG y Mongo |
| `source .env && ./scripts/deploy.sh <nombre>` | Deploy/update una Lambda |
| `source .env && ./scripts/deploy-all.sh` | Deploy/update de todas las Lambdas |
| `./scripts/invoke.sh [ruta]` | Invoca Lambda via curl |
| `awslocal logs tail /aws/lambda/mi_funcion --follow` | Logs en vivo |
| `awslocal lambda list-functions` | Listar funciones |

### BD directo

```bash
docker exec -it serveless-postgres psql -U appuser -d appdb
docker exec -it serveless-mongo mongosh -u mongoadmin -p mongopassword --authenticationDatabase admin appdb
```

## Variables de entorno (`.env`)

```
PG_USER=appuser
PG_PASSWORD=apppassword
PG_DB=appdb
MONGO_USER=mongoadmin
MONGO_PASSWORD=mongopassword
MONGO_DB=appdb
```

`.env` en `.gitignore`. Defaults funcionales para dev local.

## Actualización

### Código de la Lambda

```bash
# Editas lambdas/mi_funcion/app.py
source .env && ./scripts/deploy.sh
```

### Dependencias Python

```bash
# Editas lambdas/mi_funcion/requirements.txt
source .env && ./scripts/deploy.sh
```

### Dataset o esquema

```bash
# Cambias CSV en dataset/ o SQL en scripts/init.sh
source .env && ./scripts/init.sh  # recarga datos
source .env && ./scripts/deploy.sh
```
