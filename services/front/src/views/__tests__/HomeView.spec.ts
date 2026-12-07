import { createPinia } from 'pinia'
import { mount } from '@vue/test-utils'
import { describe, expect, it } from 'vitest'
import HomeView from '../HomeView.vue'

describe('Compteur', () => {
  it('affiche la valeur et l’incrémente à chaque clic', async () => {
    const view = mount(HomeView, { global: { plugins: [createPinia()] } })

    expect(view.get('[role="status"]').text()).toBe('Valeur : 0')
    await view.get('button').trigger('click')
    expect(view.get('[role="status"]').text()).toBe('Valeur : 1')
    await view.get('button').trigger('click')
    expect(view.get('[role="status"]').text()).toBe('Valeur : 2')
  })
})
