import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import tailwindcss from '@tailwindcss/vite'

const LAMBDA_TARGETS: Record<string, string> = {
  '/api/top-goleadores': 'https://top-goleadores-XXXXX.europe-west1.run.app',
  '/api/goles-por-seleccion': 'https://goles-por-seleccion-XXXXX.europe-west1.run.app',
  '/api/dist-posiciones': 'https://distribucion-posiciones-XXXXX.europe-west1.run.app',
  '/api/xg-goals': 'https://xg-vs-goals-XXXXX.europe-west1.run.app',
  '/api/dist-edad': 'https://distribucion-edad-XXXXX.europe-west1.run.app',
  '/api/tarjetas-equipo': 'https://tarjetas-por-equipo-XXXXX.europe-west1.run.app',
  '/api/jugadores-jovenes': 'https://jugadores-jovenes-XXXXX.europe-west1.run.app',
  '/api/peliculas-por-decada': 'https://peliculas-por-decada-XXXXX.europe-west1.run.app',
  '/api/top-directores': 'https://top-directores-XXXXX.europe-west1.run.app',
  '/api/peliculas-por-genero': 'https://peliculas-por-genero-XXXXX.europe-west1.run.app',
  '/api/peliculas-por-pais': 'https://peliculas-por-pais-XXXXX.europe-west1.run.app',
  '/api/top-peliculas-rating': 'https://top-peliculas-rating-XXXXX.europe-west1.run.app',
  '/api/top-peliculas-recaudacion': 'https://top-peliculas-recaudacion-XXXXX.europe-west1.run.app',
  '/api/budget-vs-revenue': 'https://budget-vs-revenue-XXXXX.europe-west1.run.app',
  '/api/peliculas-por-clasificacion': 'https://peliculas-por-clasificacion-XXXXX.europe-west1.run.app',
}

function buildProxy() {
  const proxy: Record<string, object> = {}
  for (const [path, target] of Object.entries(LAMBDA_TARGETS)) {
    proxy[path] = { target, changeOrigin: true }
  }
  return proxy
}

export default defineConfig({
  plugins: [tailwindcss(), vue()],
  server: { proxy: buildProxy() },
})
