<script setup lang="ts">
import { computed } from 'vue'
import type { BarSeries, ScatterSeries, ExtendedSeries } from '../lib/api'
import { api } from '../lib/api'
import { useFifaChart } from '../composables/useFifaChart'
import DashboardGrid from '../components/DashboardGrid.vue'
import DashboardCard from '../components/DashboardCard.vue'
import type { ChartData } from '../components/DashboardCard.vue'
import BarChart from '../components/charts/BarChart.vue'
import DonutChart from '../components/charts/DonutChart.vue'
import ScatterChart from '../components/charts/ScatterChart.vue'

const topGol = useFifaChart(() => api.topGoleadores())
const golesSel = useFifaChart(() => api.golesPorSeleccion())
const distPos = useFifaChart(() => api.distribucionPosiciones())
const xgGoals = useFifaChart(() => api.xgVsGoals())
const distEdad = useFifaChart(() => api.distribucionEdad())
const tarjetas = useFifaChart(() => api.tarjetasPorEquipo())
const jovenes = useFifaChart(() => api.jugadoresJovenes())

const topGolSeries = computed<BarSeries | null>(() => topGol.data.value as BarSeries | null)
const golesSelSeries = computed<BarSeries | null>(() => golesSel.data.value as BarSeries | null)
const distPosSeries = computed<BarSeries | null>(() => distPos.data.value as BarSeries | null)
const xgGoalsSeries = computed<ScatterSeries | null>(() => xgGoals.data.value as ScatterSeries | null)
const distEdadSeries = computed<BarSeries | null>(() => distEdad.data.value as BarSeries | null)
const tarjetasSeries = computed<BarSeries | null>(() => tarjetas.data.value as BarSeries | null)
const jovenesSeries = computed<ExtendedSeries | null>(() => jovenes.data.value as ExtendedSeries | null)
</script>

<template>
  <DashboardGrid>
    <DashboardCard
      title="Top 10 Goleadores"
      description="Jugadores con más goles en el torneo"
      :loading="topGol.loading.value"
      :error="topGol.error.value"
      chart-type="bar"
      :chart-data="topGolSeries as ChartData | null"
      :extra-options="{ horizontal: true, color: '#22c55e' }"
    >
      <BarChart
        v-if="topGolSeries"
        :labels="topGolSeries.labels"
        :values="topGolSeries.values!"
        horizontal
        color="#22c55e"
      />
    </DashboardCard>

    <DashboardCard
      title="Goles por Selección"
      description="Goles totales acumulados por equipo"
      :loading="golesSel.loading.value"
      :error="golesSel.error.value"
      chart-type="bar"
      :chart-data="golesSelSeries as ChartData | null"
      :extra-options="{ color: '#3b82f6' }"
    >
      <BarChart
        v-if="golesSelSeries"
        :labels="golesSelSeries.labels"
        :values="golesSelSeries.values!"
        color="#3b82f6"
      />
    </DashboardCard>

    <DashboardCard
      title="Distribución por Posición"
      description="Cantidad de jugadores en cada posición"
      :loading="distPos.loading.value"
      :error="distPos.error.value"
      chart-type="donut"
      :chart-data="distPosSeries as ChartData | null"
    >
      <DonutChart
        v-if="distPosSeries"
        :labels="distPosSeries.labels"
        :values="distPosSeries.values!"
      />
    </DashboardCard>

    <DashboardCard
      title="xG vs Goles por Equipo"
      description="Promedio de goles esperados vs goles reales"
      :loading="xgGoals.loading.value"
      :error="xgGoals.error.value"
      chart-type="scatter"
      :chart-data="xgGoalsSeries as ChartData | null"
      :extra-options="{ xAxisLabel: 'xG promedio', yAxisLabel: 'Goles promedio' }"
    >
      <ScatterChart
        v-if="xgGoalsSeries"
        :labels="xgGoalsSeries.labels"
        :x="xgGoalsSeries.x!"
        :y="xgGoalsSeries.y!"
      />
    </DashboardCard>

    <DashboardCard
      title="Distribución de Edad"
      description="Jugadores por rango etario"
      :loading="distEdad.loading.value"
      :error="distEdad.error.value"
      chart-type="bar"
      :chart-data="distEdadSeries as ChartData | null"
      :extra-options="{ color: '#a855f7' }"
    >
      <BarChart
        v-if="distEdadSeries"
        :labels="distEdadSeries.labels"
        :values="distEdadSeries.values!"
        color="#a855f7"
      />
    </DashboardCard>

    <DashboardCard
      title="Tarjetas Amarillas por Equipo"
      description="Total de amarillas acumuladas por selección"
      :loading="tarjetas.loading.value"
      :error="tarjetas.error.value"
      chart-type="bar"
      :chart-data="tarjetasSeries as ChartData | null"
      :extra-options="{ color: '#f59e0b' }"
    >
      <BarChart
        v-if="tarjetasSeries"
        :labels="tarjetasSeries.labels"
        :values="tarjetasSeries.values!"
        color="#f59e0b"
      />
    </DashboardCard>

    <DashboardCard
      title="Jugadores más Jóvenes"
      description="Top 20 jugadores con menor edad"
      :loading="jovenes.loading.value"
      :error="jovenes.error.value"
      chart-type="bar"
      :chart-data="jovenesSeries as ChartData | null"
      :extra-options="{ horizontal: true, color: '#06b6d4' }"
    >
      <BarChart
        v-if="jovenesSeries"
        :labels="jovenesSeries.labels"
        :values="jovenesSeries.values!"
        horizontal
        color="#06b6d4"
      />
    </DashboardCard>
  </DashboardGrid>
</template>
