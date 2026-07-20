<script setup lang="ts">
import { computed } from 'vue'
import VChart from 'vue-echarts'

interface TooltipRow {
  label: string
  values: (string | number)[]
}

interface Props {
  labels: string[]
  x: number[]
  y: number[]
  logScale?: boolean
  xAxisLabel?: string
  yAxisLabel?: string
  color?: string
  height?: string
  tooltipExtra?: TooltipRow[]
}

const props = withDefaults(defineProps<Props>(), {
  logScale: false,
  xAxisLabel: '',
  yAxisLabel: '',
  color: '#3b82f6',
  height: '300px',
})

const option = computed(() => {
  const xType = props.logScale ? 'log' as const : 'value' as const
  const yType = props.logScale ? 'log' as const : 'value' as const

  const formatter = (params: { name: string; value: number[]; dataIndex: number }) => {
    let html = `<strong>${params.name}</strong>`
    if (props.xAxisLabel) html += `<br/>${props.xAxisLabel}: ${params.value[0].toLocaleString()}`
    else html += `<br/>X: ${params.value[0].toLocaleString()}`
    if (props.yAxisLabel) html += `<br/>${props.yAxisLabel}: ${params.value[1].toLocaleString()}`
    else html += `<br/>Y: ${params.value[1].toLocaleString()}`
    if (props.tooltipExtra) {
      for (const row of props.tooltipExtra) {
        html += `<br/>${row.label}: ${row.values[params.dataIndex]}`
      }
    }
    return html
  }

  return {
    tooltip: {
      trigger: 'item' as const,
      formatter,
    },
    grid: {
      left: '5%',
      right: '10%',
      top: '5%',
      bottom: '10%',
      containLabel: true,
    },
    xAxis: {
      name: props.xAxisLabel,
      type: xType,
      axisLabel: { fontSize: 10 },
      min: props.logScale ? 1 : undefined,
    },
    yAxis: {
      name: props.yAxisLabel,
      type: yType,
      axisLabel: { fontSize: 10 },
      min: props.logScale ? 1 : undefined,
    },
    series: [{
      type: 'scatter' as const,
      symbolSize: 10,
      data: props.labels.map((label, i) => ({
        name: label,
        value: [props.x[i], props.y[i]],
      })),
      itemStyle: { color: props.color },
      label: {
        show: true,
        formatter: (params: { name: string }) => params.name,
        position: 'right' as const,
        fontSize: 9,
        color: 'var(--foreground)',
      },
    }],
  }
})
</script>

<template>
  <VChart :option="option" autoresize :style="{ width: '100%', height: props.height }" />
</template>
