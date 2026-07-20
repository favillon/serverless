export type Datasource = 'postgres' | 'mongo'
export type Tab = 'futbol' | 'peliculas'

export interface BarSeries {
  labels: string[]
  values: number[]
}

export interface ScatterSeries {
  labels: string[]
  x: number[]
  y: number[]
}

export interface ExtendedSeries {
  labels: string[]
  values?: number[]
  x?: number[]
  y?: number[]
  directors?: string[]
  years?: (number | string)[]
  teams?: string[]
  positions?: string[]
  nationalities?: string[]
}

export interface DualResponse {
  postgres: BarSeries | ScatterSeries | ExtendedSeries | { error: string }
  mongo: BarSeries | ScatterSeries | ExtendedSeries | { error: string }
}

function apiUrl(key: string): string {
  const url = import.meta.env[key] as string | undefined
  if (!url) throw new Error(`Missing env var: ${key}`)
  return url
}

async function fetchSeries(url: string): Promise<DualResponse> {
  const res = await fetch(url)
  if (!res.ok) throw new Error(`HTTP ${res.status}: ${res.statusText}`)
  return res.json()
}

export const api = {
  topGoleadores: () => fetchSeries(apiUrl('VITE_API_TOP_GOLEADORES')),
  golesPorSeleccion: () => fetchSeries(apiUrl('VITE_API_GOLES_SELECCION')),
  distribucionPosiciones: () => fetchSeries(apiUrl('VITE_API_DIST_POSICIONES')),
  xgVsGoals: () => fetchSeries(apiUrl('VITE_API_XG_VS_GOALS')),
  distribucionEdad: () => fetchSeries(apiUrl('VITE_API_DIST_EDAD')),
  tarjetasPorEquipo: () => fetchSeries(apiUrl('VITE_API_TARJETAS_EQUIPO')),
  jugadoresJovenes: () => fetchSeries(apiUrl('VITE_API_JUGADORES_JOVENES')),
  peliculasPorDecada: () => fetchSeries(apiUrl('VITE_API_PELICULAS_POR_DECADA')),
  topDirectores: () => fetchSeries(apiUrl('VITE_API_TOP_DIRECTORES')),
  peliculasPorGenero: () => fetchSeries(apiUrl('VITE_API_PELICULAS_POR_GENERO')),
  peliculasPorPais: () => fetchSeries(apiUrl('VITE_API_PELICULAS_POR_PAIS')),
  topPeliculasRating: () => fetchSeries(apiUrl('VITE_API_TOP_PELICULAS_RATING')),
  topPeliculasRecaudacion: () => fetchSeries(apiUrl('VITE_API_TOP_PELICULAS_RECAUDACION')),
  budgetVsRevenue: () => fetchSeries(apiUrl('VITE_API_BUDGET_VS_REVENUE')),
  peliculasPorClasificacion: () => fetchSeries(apiUrl('VITE_API_PELICULAS_POR_CLASIFICACION')),
}
