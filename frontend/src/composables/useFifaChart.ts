import { ref, watchEffect, type Ref } from 'vue'

export function useFifaChart<T>(
  fetcher: () => Promise<T>,
  initialLoading = true,
) {
  const data: Ref<T | null> = ref(null)
  const loading = ref(initialLoading)
  const error = ref<string | null>(null)

  async function load() {
    loading.value = true
    error.value = null
    try {
      data.value = await fetcher()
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
