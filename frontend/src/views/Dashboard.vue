<script setup lang="ts">
import { inject, type Ref } from 'vue'
import type { Tab } from '../lib/api'
import FutbolDashboard from './FutbolDashboard.vue'
import PeliculasDashboard from './PeliculasDashboard.vue'

const tab = inject<Ref<Tab>>('tab')!
</script>

<template>
  <FutbolDashboard v-if="tab === 'futbol'" />
  <PeliculasDashboard v-else-if="tab === 'peliculas'" />
</template>
