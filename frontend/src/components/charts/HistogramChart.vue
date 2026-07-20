<script setup lang="ts">
import { computed } from 'vue'
import VChart from 'vue-echarts'

interface Props {
  labels: string[]
  values: number[]
}

const props = defineProps<Props>()

const option = computed(() => ({
  tooltip: {
    trigger: 'axis' as const,
    axisPointer: { type: 'shadow' as const },
  },
  grid: {
    left: '5%',
    right: '5%',
    top: '5%',
    bottom: '10%',
    containLabel: true,
  },
  xAxis: {
    type: 'category' as const,
    data: props.labels,
    axisLabel: { fontSize: 10 },
  },
  yAxis: {
    type: 'value' as const,
    axisLabel: { fontSize: 10 },
  },
  series: [{
    type: 'bar' as const,
    data: props.values.map((v) => ({
      value: v,
      itemStyle: {
        color: v > 3 ? '#ef4444' : '#3b82f6',
      },
    })),
    barWidth: '60%',
  }],
}))
</script>

<template>
  <VChart :option="option" autoresize style="width: 100%; height: 300px" />
</template>
