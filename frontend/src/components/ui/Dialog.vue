<script setup lang="ts">
import { watch, onUnmounted } from 'vue'
import Card from './Card.vue'
import CardHeader from './CardHeader.vue'
import CardContent from './CardContent.vue'
import CardTitle from './CardTitle.vue'
import Button from './Button.vue'
import { X } from 'lucide-vue-next'

interface Props {
  open: boolean
  title?: string
}

const props = defineProps<Props>()
const emit = defineEmits<{ 'update:open': [value: boolean] }>()

function onKey(e: KeyboardEvent) {
  if (e.key === 'Escape') emit('update:open', false)
}

watch(() => props.open, (v) => {
  if (v) {
    window.addEventListener('keydown', onKey)
    document.body.style.overflow = 'hidden'
  } else {
    window.removeEventListener('keydown', onKey)
    document.body.style.overflow = ''
  }
})

onUnmounted(() => {
  window.removeEventListener('keydown', onKey)
  document.body.style.overflow = ''
})
</script>

<template>
  <Teleport to="body">
    <Transition name="dialog">
      <div
        v-if="open"
        class="fixed inset-0 z-50 flex items-center justify-center p-4"
      >
        <div class="absolute inset-0 bg-black/50 backdrop-blur-sm" @click="emit('update:open', false)" />
        <Card class="relative w-full max-w-5xl max-h-[90vh] overflow-hidden flex flex-col shadow-2xl">
          <CardHeader class="flex-row items-center justify-between border-b shrink-0">
            <CardTitle>{{ title }}</CardTitle>
            <Button variant="ghost" size="icon" @click="emit('update:open', false)">
              <X class="h-4 w-4" />
            </Button>
          </CardHeader>
          <CardContent class="overflow-y-auto p-6">
            <slot />
          </CardContent>
        </Card>
      </div>
    </Transition>
  </Teleport>
</template>

<style>
.dialog-enter-active,
.dialog-leave-active {
  transition: opacity 0.2s ease;
}
.dialog-enter-active > *,
.dialog-leave-active > * {
  transition: transform 0.2s ease, opacity 0.2s ease;
}
.dialog-enter-from,
.dialog-leave-to {
  opacity: 0;
}
.dialog-enter-from > * {
  transform: scale(0.95);
  opacity: 0;
}
.dialog-leave-to > * {
  transform: scale(0.95);
  opacity: 0;
}
</style>
