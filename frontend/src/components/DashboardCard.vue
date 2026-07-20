<script setup lang="ts">
import { ref } from 'vue'
import Card from './ui/Card.vue'
import CardHeader from './ui/CardHeader.vue'
import CardContent from './ui/CardContent.vue'
import CardTitle from './ui/CardTitle.vue'
import CardDescription from './ui/CardDescription.vue'
import Badge from './ui/Badge.vue'
import Skeleton from './ui/Skeleton.vue'
import Button from './ui/Button.vue'
import Dialog from './ui/Dialog.vue'
import DataTable from './ui/DataTable.vue'
import BarChart from './charts/BarChart.vue'
import DonutChart from './charts/DonutChart.vue'
import ScatterChart from './charts/ScatterChart.vue'
import { AlertTriangle, Maximize2 } from 'lucide-vue-next'

export interface ChartData {
  labels: string[]
  values?: number[]
  x?: number[]
  y?: number[]
  directors?: string[]
  years?: (string | number)[]
}

export interface ExtraOptions {
  horizontal?: boolean
  color?: string
  logScale?: boolean
  xAxisLabel?: string
  yAxisLabel?: string
  tooltipExtra?: { label: string; values: (string | number)[] }[]
}

interface Props {
  title: string
  description?: string
  datasource: string
  loading: boolean
  error: string | null
  chartType?: 'bar' | 'donut' | 'scatter'
  chartData?: ChartData | null
  extraOptions?: ExtraOptions
}

const props = defineProps<Props>()
const open = ref(false)
</script>

<template>
  <Card class="h-full">
    <CardHeader>
      <div class="flex items-start justify-between gap-2">
        <div class="min-w-0">
          <CardTitle>{{ title }}</CardTitle>
          <CardDescription v-if="description">{{ description }}</CardDescription>
        </div>
        <div class="flex items-center gap-1 shrink-0">
          <Button
            v-if="chartData"
            variant="ghost"
            size="icon"
            class="h-7 w-7"
            title="Expandir gráfica"
            @click="open = true"
          >
            <Maximize2 class="h-3.5 w-3.5" />
          </Button>
          <Badge :variant="datasource === 'postgres' ? 'default' : 'secondary'">
            {{ datasource === 'postgres' ? 'PG' : 'Mongo' }}
          </Badge>
        </div>
      </div>
    </CardHeader>
    <CardContent>
      <div v-if="loading" class="space-y-3">
        <Skeleton class="h-[300px] w-full rounded-lg" />
      </div>
      <div v-else-if="error" class="flex items-center gap-2 text-destructive py-8 justify-center">
        <AlertTriangle class="h-5 w-5" />
        <span class="text-sm">{{ error }}</span>
      </div>
      <slot v-else />
    </CardContent>

    <Dialog v-model:open="open" :title="title">
      <div class="space-y-6">
        <!-- Chart grande -->
        <div v-if="chartType === 'bar' && chartData">
          <BarChart
            :labels="chartData.labels"
            :values="chartData.values ?? []"
            :horizontal="extraOptions?.horizontal"
            :color="extraOptions?.color"
            :tooltip-extra="extraOptions?.tooltipExtra"
            height="55vh"
          />
        </div>
        <div v-else-if="chartType === 'donut' && chartData">
          <DonutChart
            :labels="chartData.labels"
            :values="chartData.values ?? []"
            height="55vh"
          />
        </div>
        <div v-else-if="chartType === 'scatter' && chartData">
          <ScatterChart
            :labels="chartData.labels"
            :x="chartData.x ?? []"
            :y="chartData.y ?? []"
            :log-scale="extraOptions?.logScale"
            :x-axis-label="extraOptions?.xAxisLabel"
            :y-axis-label="extraOptions?.yAxisLabel"
            :tooltip-extra="extraOptions?.tooltipExtra"
            height="55vh"
          />
        </div>

        <!-- Tabla de datos -->
        <DataTable v-if="chartData" :data="chartData" />
      </div>
    </Dialog>
  </Card>
</template>
