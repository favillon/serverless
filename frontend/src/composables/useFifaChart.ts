import { ref, watchEffect, type Ref } from 'vue'
import type { Datasource, DualResponse } from '../lib/api'

export function useFifaChart<T>(
  fetcher: (ds: Datasource) => Promise<T>,
  datasource: Ref<Datasource>,
  initialLoading = true,
) {
  const data = ref<T | null>(null) as Ref<T | null>
  const loading = ref(initialLoading)
  const error = ref<string | null>(null)

  async function load() {
    loading.value = true
    error.value = null
    try {
      data.value = await fetcher(datasource.value)
    } catch (e) {
      error.value = e instanceof Error ? e.message : String(e)
    } finally {
      loading.value = false
    }
  }

  watchEffect(() => {
    load()
  })

  return { data, loading, error, reload: load }
}

export function extractSeries(
  response: DualResponse | null,
  ds: Datasource,
): { labels: string[]; values?: number[]; x?: number[]; y?: number[] } | null {
  if (!response) return null
  const source = response[ds]
  if ('error' in source) return null
  return source as { labels: string[]; values?: number[]; x?: number[]; y?: number[] }
}
