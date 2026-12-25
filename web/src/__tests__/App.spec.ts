import { afterEach, describe, expect, it, vi } from 'vitest'

import { flushPromises, mount } from '@vue/test-utils'
import HomeView from '@/views/HomeView.vue'

describe('HomeView', () => {
  afterEach(() => vi.unstubAllGlobals())

  it('показывает ответ API', async () => {
    const body = { status: 'ok', details: { database: { status: 'up' } } }
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue({ json: async () => body }))

    const wrapper = mount(HomeView)
    await flushPromises()

    expect(wrapper.text()).toContain('API: ok')
    expect(wrapper.text()).toContain('database: up')
  })

  it('сообщает, что API не отвечает', async () => {
    vi.stubGlobal('fetch', vi.fn().mockRejectedValue(new Error('нет связи')))

    const wrapper = mount(HomeView)
    await flushPromises()

    expect(wrapper.text()).toContain('API не отвечает')
  })
})
