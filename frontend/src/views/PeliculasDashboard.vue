<script setup lang="ts">
import { computed } from 'vue'
import type { BarSeries, ExtendedSeries } from '../lib/api'
import { api } from '../lib/api'
import { useFifaChart } from '../composables/useFifaChart'
import DashboardGrid from '../components/DashboardGrid.vue'
import DashboardCard from '../components/DashboardCard.vue'
import type { ChartData } from '../components/DashboardCard.vue'
import BarChart from '../components/charts/BarChart.vue'
import DonutChart from '../components/charts/DonutChart.vue'
import ScatterChart from '../components/charts/ScatterChart.vue'

const peliculasDecada = useFifaChart(() => api.peliculasPorDecada())
const topDirectores = useFifaChart(() => api.topDirectores())
const peliculasGenero = useFifaChart(() => api.peliculasPorGenero())
const peliculasPais = useFifaChart(() => api.peliculasPorPais())
const topRating = useFifaChart(() => api.topPeliculasRating())
const topRecaudacion = useFifaChart(() => api.topPeliculasRecaudacion())
const budgetRevenue = useFifaChart(() => api.budgetVsRevenue())
const clasificacion = useFifaChart(() => api.peliculasPorClasificacion())

const decadaSeries = computed<BarSeries | null>(() => peliculasDecada.data.value as BarSeries | null)
const directoresSeries = computed<BarSeries | null>(() => topDirectores.data.value as BarSeries | null)
const generoSeries = computed<BarSeries | null>(() => peliculasGenero.data.value as BarSeries | null)
const paisSeries = computed<BarSeries | null>(() => peliculasPais.data.value as BarSeries | null)
const ratingSeries = computed<ExtendedSeries | null>(() => topRating.data.value as ExtendedSeries | null)
const recaudacionSeries = computed<ExtendedSeries | null>(() => topRecaudacion.data.value as ExtendedSeries | null)
const budgetSeries = computed<ExtendedSeries | null>(() => budgetRevenue.data.value as ExtendedSeries | null)
const clasifSeries = computed<BarSeries | null>(() => clasificacion.data.value as BarSeries | null)
</script>

<template>
  <DashboardGrid>
    <DashboardCard
      title="Películas por Década"
      description="Cantidad de películas por década"
      :loading="peliculasDecada.loading.value"
      :error="peliculasDecada.error.value"
      chart-type="bar"
      :chart-data="decadaSeries as ChartData | null"
      :extra-options="{ color: '#a855f7' }"
    >
      <BarChart
        v-if="decadaSeries"
        :labels="decadaSeries.labels"
        :values="decadaSeries.values!"
        color="#a855f7"
      />
    </DashboardCard>

    <DashboardCard
      title="Top 10 Directores"
      description="Directores con más películas"
      :loading="topDirectores.loading.value"
      :error="topDirectores.error.value"
      chart-type="bar"
      :chart-data="directoresSeries as ChartData | null"
      :extra-options="{ horizontal: true, color: '#22c55e' }"
    >
      <BarChart
        v-if="directoresSeries"
        :labels="directoresSeries.labels"
        :values="directoresSeries.values!"
        horizontal
        color="#22c55e"
      />
    </DashboardCard>

    <DashboardCard
      title="Distribución por Género"
      description="Películas por género principal"
      :loading="peliculasGenero.loading.value"
      :error="peliculasGenero.error.value"
      chart-type="donut"
      :chart-data="generoSeries as ChartData | null"
    >
      <DonutChart
        v-if="generoSeries"
        :labels="generoSeries.labels"
        :values="generoSeries.values!"
      />
    </DashboardCard>

    <DashboardCard
      title="Distribución por País"
      description="País de producción"
      :loading="peliculasPais.loading.value"
      :error="peliculasPais.error.value"
      chart-type="donut"
      :chart-data="paisSeries as ChartData | null"
    >
      <DonutChart
        v-if="paisSeries"
        :labels="paisSeries.labels"
        :values="paisSeries.values!"
      />
    </DashboardCard>

    <DashboardCard
      title="Top 10 IMDb Rating"
      description="Películas mejor calificadas"
      :loading="topRating.loading.value"
      :error="topRating.error.value"
      chart-type="bar"
      :chart-data="ratingSeries as ChartData | null"
      :extra-options="{
        horizontal: true,
        color: '#3b82f6',
        tooltipExtra: [
          { label: 'Director', values: ratingSeries?.directors ?? [] },
          { label: 'Año', values: ratingSeries?.years ?? [] },
        ],
      }"
    >
      <BarChart
        v-if="ratingSeries"
        :labels="ratingSeries.labels"
        :values="ratingSeries.values!"
        horizontal
        color="#3b82f6"
        :tooltip-extra="[
          { label: 'Director', values: ratingSeries.directors ?? [] },
          { label: 'Año', values: ratingSeries.years ?? [] },
        ]"
      />
    </DashboardCard>

    <DashboardCard
      title="Top 10 Recaudación"
      description="Películas con mayor recaudación"
      :loading="topRecaudacion.loading.value"
      :error="topRecaudacion.error.value"
      chart-type="bar"
      :chart-data="recaudacionSeries as ChartData | null"
      :extra-options="{
        horizontal: true,
        color: '#16a34a',
        tooltipExtra: [
          { label: 'Director', values: recaudacionSeries?.directors ?? [] },
          { label: 'Año', values: recaudacionSeries?.years ?? [] },
        ],
      }"
    >
      <BarChart
        v-if="recaudacionSeries"
        :labels="recaudacionSeries.labels"
        :values="recaudacionSeries.values!"
        horizontal
        color="#16a34a"
        :tooltip-extra="[
          { label: 'Director', values: recaudacionSeries.directors ?? [] },
          { label: 'Año', values: recaudacionSeries.years ?? [] },
        ]"
      />
    </DashboardCard>

    <DashboardCard
      title="Presupuesto vs Recaudación"
      description="Relación inversión-ingresos (escala log)"
      :loading="budgetRevenue.loading.value"
      :error="budgetRevenue.error.value"
      chart-type="scatter"
      :chart-data="budgetSeries as ChartData | null"
      :extra-options="{
        logScale: true,
        color: '#eab308',
        xAxisLabel: 'Presupuesto (USD)',
        yAxisLabel: 'Recaudación (USD)',
        tooltipExtra: [
          { label: 'Director', values: budgetSeries?.directors ?? [] },
          { label: 'Año', values: budgetSeries?.years ?? [] },
        ],
      }"
    >
      <ScatterChart
        v-if="budgetSeries"
        :labels="budgetSeries.labels"
        :x="budgetSeries.x!"
        :y="budgetSeries.y!"
        logScale
        xAxisLabel="Presupuesto (USD)"
        yAxisLabel="Recaudación (USD)"
        color="#eab308"
        :tooltip-extra="[
          { label: 'Director', values: budgetSeries.directors ?? [] },
          { label: 'Año', values: budgetSeries.years ?? [] },
        ]"
      />
    </DashboardCard>

    <DashboardCard
      title="Distribución por Clasificación"
      description="Clasificación por edades"
      :loading="clasificacion.loading.value"
      :error="clasificacion.error.value"
      chart-type="donut"
      :chart-data="clasifSeries as ChartData | null"
    >
      <DonutChart
        v-if="clasifSeries"
        :labels="clasifSeries.labels"
        :values="clasifSeries.values!"
      />
    </DashboardCard>
  </DashboardGrid>
</template>
