import { describe, it, expect, vi, beforeEach } from 'vitest'
import { tweetHandler } from '../src/tweetHandler'

// Simula un entorno Cloudflare simple
const createContext = (body: any, sendMock: any) => ({
  req: { json: async () => body },
  json: (obj: any, status = 200) => ({ body: obj, status }),
  env: { TWEET_QUEUE: { send: sendMock } },
})

describe('tweetHandler', () => {
  let sendMock: any

  beforeEach(() => {
    sendMock = vi.fn().mockResolvedValue(true)
  })

  it('✅ debe encolar tweet correctamente con datos válidos', async () => {
    const c = createContext({ user: 'oscar', content: 'Hola desde test!' }, sendMock)
    const res = await tweetHandler(c as any)

    expect(res.status).toBe(200)
    expect(res.body.message).toContain('encolado')
    expect(sendMock).toHaveBeenCalledOnce()
  })

  it('❌ debe devolver error 400 si falta user o content', async () => {
    const c = createContext({ user: '', content: '' }, sendMock)
    const res = await tweetHandler(c as any)

    expect(res.status).toBe(400)
    expect(res.body.error).toContain('requeridos')
    expect(sendMock).not.toHaveBeenCalled()
  })

  it('❌ debe manejar errores internos correctamente', async () => {
    sendMock.mockRejectedValue(new Error('Error simulado'))
    const c = createContext({ user: 'test', content: 'Hola mundo' }, sendMock)

    const res = await tweetHandler(c as any)
    expect(res.status).toBe(500)
    expect(res.body.error).toContain('interno')
  })
})
