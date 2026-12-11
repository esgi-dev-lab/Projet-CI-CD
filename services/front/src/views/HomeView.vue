<script setup lang="ts">
import { useCounterStore } from '../stores/counter'

const counter = useCounterStore()
</script>

<template>
  <main>
    <h2>Compteur (v0.2.0)</h2>
    <p role="status">Valeur : {{ counter.count }}</p>
    <button type="button" @click="counter.increment">Incrémenter</button>
  </main>
</template>
