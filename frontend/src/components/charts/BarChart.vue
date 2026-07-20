<script setup lang="ts">
import { computed } from 'vue'
import VChart from 'vue-echarts'

interface TooltipRow {
  label: string
  values: (string | number)[]
}

interface Props {
  labels: string[]
  values: number[]
  horizontal?: boolean
  color?: string
  height?: string
  tooltipExtra?: TooltipRow[]
}

const props = withDefaults(defineProps<Props>(), {
  horizontal: false,
  color: '#3b82f6',
  height: '300px',
})

const option = computed(() => ({
  tooltip: {
    trigger: 'axis' as const,
    axisPointer: { type: 'shadow' as const },
    formatter: (params: any[]) => {
      if (!params.length) return ''
      const p = params[0]
      let html = `<strong>${p.name}</strong><br/>Valor: <strong>${p.value}</strong>`
      if (props.tooltipExtra) {
        for (const row of props.tooltipExtra) {
          html += `<br/>${row.label}: ${row.values[p.dataIndex]}`
        }
      }
      return html
    },
  },
  grid: {
    left: props.horizontal ? '25%' : '5%',
    right: '5%',
    top: '5%',
    bottom: '10%',
    containLabel: true,
  },
  xAxis: {
    type: props.horizontal ? 'value' as const : 'category' as const,
    data: props.horizontal ? undefined : props.labels,
    axisLabel: {
      rotate: props.horizontal ? 0 : 45,
      fontSize: 10,
      interval: props.horizontal ? undefined : 'auto' as const,
    },
  },
  yAxis: {
    type: props.horizontal ? 'category' as const : 'value' as const,
    data: props.horizontal ? props.labels.slice().reverse() : undefined,
  },
  series: [{
    type: 'bar' as const,
    data: props.horizontal ? props.values.slice().reverse() : props.values,
    itemStyle: { color: props.color },
    barMaxWidth: 32,
  }],
}))
</script>

<template>
  <VChart :option="option" autoresize :style="{ width: '100%', height: props.height }" />
</template>
