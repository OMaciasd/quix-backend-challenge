import { describe, it, expect, vi } from 'vitest'
import { createTweet } from '../src/tweetService'

describe('tweetService', () => {
  it('✅ debe encolar un tweet con user y content', async () => {
    const sendMock = vi.fn().mockResolvedValue(true)
    const env = { TWEET_QUEUE: { send: sendMock } }
    const data = { user: 'oscar', content: 'Probando servicio' }

    const res = await createTweet(env, data)

    expect(res.message).toContain('encolado')
    expect(sendMock).toHaveBeenCalledOnce()
    expect(res.tweet.user).toBe('oscar')
  })

  it('❌ debe lanzar error si falta la cola en env', async () => {
    const env = {} as any
    const data = { user: 'oscar', content: 'Test' }

    await expect(createTweet(env, data)).rejects.toThrow()
  })
})
