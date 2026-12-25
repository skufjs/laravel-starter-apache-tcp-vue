<script setup lang="ts">
import { onMounted, ref } from 'vue'

interface Health {
  status: string
  details: Record<string, { status: string }>
}

const health = ref<Health>()
const loading = ref(false)

// Запрос делает браузер. Vite (в production — Nginx) передаёт его в Laravel
async function load() {
  loading.value = true
  try {
    const response = await fetch('/api/health')
    const body = await response.json()
    // Если база или Redis не отвечают, Laravel вернёт 503 и подробности в details
    health.value = body.details ? body : undefined
  } catch {
    // Ответил не Laravel: до API запрос не дошёл
    health.value = undefined
  } finally {
    loading.value = false
  }
}

onMounted(load)
</script>

<template>
  <main>
    <h1>Laravel + Vue</h1>
    <p v-if="loading && !health">Загрузка…</p>
    <p v-else-if="!health">API не отвечает</p>
    <template v-else>
      <p>API: {{ health.status }}</p>
      <ul>
        <li v-for="(check, name) in health.details" :key="name">{{ name }}: {{ check.status }}</li>
      </ul>
    </template>
    <button :disabled="loading" @click="load">Проверить ещё раз</button>
  </main>
</template>
