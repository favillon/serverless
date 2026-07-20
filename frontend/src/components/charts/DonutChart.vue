<script setup lang="ts">
import { computed } from 'vue'
import VChart from 'vue-echarts'

interface Props {
  labels: string[]
  values: number[]
  height?: string
}

const props = withDefaults(defineProps<Props>(), {
  height: '300px',
})

const option = computed(() => ({
  tooltip: {
    trigger: 'item' as const,
    formatter: '{b}: {c} ({d}%)',
  },
  series: [{
    type: 'pie' as const,
    radius: ['40%', '70%'],
    avoidLabelOverlap: false,
    padAngle: 2,
    itemStyle: {
      borderRadius: 4,
    },
    label: {
      show: true,
      position: 'outside' as const,
      formatter: '{b}: {d}%',
      fontSize: 11,
    },
    emphasis: {
      label: {
        show: true,
        fontSize: 14,
        fontWeight: 'bold' as const,
      },
    },
    data: props.labels.map((label, i) => ({
      name: label,
      value: props.values[i],
    })),
  }],
}))
</script>

<template>
  <VChart :option="option" autoresize :style="{ width: '100%', height: props.height }" />
</template>
