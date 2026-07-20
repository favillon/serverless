<script setup lang="ts">
import { computed } from 'vue'

export interface TableData {
  labels: string[]
  values?: number[]
  x?: number[]
  y?: number[]
  directors?: string[]
  years?: (string | number)[]
}

const props = defineProps<{ data: TableData }>()

const columns = computed(() => {
  const cols = ['#', 'Título']
  if (props.data.values) cols.push('Valor')
  if (props.data.x) cols.push('X')
  if (props.data.y) cols.push('Y')
  if (props.data.directors) cols.push('Director')
  if (props.data.years) cols.push('Año')
  return cols
})

const rows = computed(() =>
  props.data.labels.map((label, i) => {
    const row: (string | number)[] = [i + 1, label]
    if (props.data.values) row.push(props.data.values[i])
    if (props.data.x) row.push(props.data.x[i].toLocaleString())
    if (props.data.y) row.push(props.data.y[i].toLocaleString())
    if (props.data.directors) row.push(props.data.directors[i])
    if (props.data.years) row.push(props.data.years[i])
    return row
  }),
)
</script>

<template>
  <div class="overflow-x-auto rounded-lg border">
    <table class="w-full text-sm">
      <thead>
        <tr class="bg-secondary">
          <th v-for="col in columns" :key="col" class="px-4 py-2 text-left font-medium text-secondary-foreground">
            {{ col }}
          </th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="(row, i) in rows" :key="i" class="border-t hover:bg-muted/50 transition-colors">
          <td v-for="(cell, j) in row" :key="j" class="px-4 py-2 text-foreground">
            <span v-if="j === 0" class="text-muted-foreground text-xs">{{ cell }}</span>
            <span v-else-if="j === 1" class="font-medium">{{ cell }}</span>
            <span v-else>{{ cell }}</span>
          </td>
        </tr>
      </tbody>
    </table>
  </div>
</template>
