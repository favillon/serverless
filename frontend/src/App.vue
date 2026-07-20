<script setup lang="ts">
import { ref, provide, onMounted } from 'vue'
import type { Datasource, Tab } from './lib/api'
import { Moon, Sun, Database } from 'lucide-vue-next'
import Button from './components/ui/Button.vue'
import Dashboard from './views/Dashboard.vue'

const dark = ref(false)
const datasource = ref<Datasource>('postgres')
const tab = ref<Tab>('peliculas')

provide('datasource', datasource)
provide('tab', tab)

function toggleDark() {
  dark.value = !dark.value
  document.documentElement.classList.toggle('dark', dark.value)
}

onMounted(() => {
  const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches
  dark.value = prefersDark
  document.documentElement.classList.toggle('dark', prefersDark)
})
</script>

<template>
  <div class="min-h-screen bg-background">
    <header class="border-b sticky top-0 z-10 bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/60">
      <div class="max-w-7xl mx-auto px-6 h-14 flex items-center justify-between">
        <div class="flex items-center gap-3">
          <Database class="h-5 w-5 text-primary" />
          <h1 class="text-lg font-semibold hidden sm:block">IMDb / FIFA  Dashboard</h1>
        </div>
        <div class="flex items-center gap-3">
          <div class="flex items-center gap-1 bg-secondary rounded-full p-1">
            <button
              class="px-3 py-1 text-xs font-medium rounded-full transition-colors"
              :class="tab === 'peliculas' ? 'bg-background text-foreground shadow-sm' : 'text-muted-foreground hover:text-foreground'"
              @click="tab = 'peliculas'"
            >
              🎬 Películas
            </button>
            <button
              class="px-3 py-1 text-xs font-medium rounded-full transition-colors"
              :class="tab === 'futbol' ? 'bg-background text-foreground shadow-sm' : 'text-muted-foreground hover:text-foreground'"
              @click="tab = 'futbol'"
            >
              ⚽ Fútbol
            </button>
          </div>
          <div class="flex items-center gap-1 bg-secondary rounded-full p-1">
            <button
              class="px-3 py-1 text-xs font-medium rounded-full transition-colors"
              :class="datasource === 'postgres' ? 'bg-background text-foreground shadow-sm' : 'text-muted-foreground hover:text-foreground'"
              @click="datasource = 'postgres'"
            >
              PG
            </button>
            <button
              class="px-3 py-1 text-xs font-medium rounded-full transition-colors"
              :class="datasource === 'mongo' ? 'bg-background text-foreground shadow-sm' : 'text-muted-foreground hover:text-foreground'"
              @click="datasource = 'mongo'"
            >
              Mongo
            </button>
          </div>
          <Button variant="ghost" size="icon" @click="toggleDark" :title="dark ? 'Modo claro' : 'Modo oscuro'">
            <Sun v-if="dark" class="h-4 w-4" />
            <Moon v-else class="h-4 w-4" />
          </Button>
        </div>
      </div>
    </header>
    <main class="max-w-7xl mx-auto">
      <Dashboard />
    </main>
  </div>
</template>
