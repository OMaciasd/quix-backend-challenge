import type { Context } from 'hono'
import { createTweet } from './tweetService'

// Handler HTTP principal (POST /tweet)
export const tweetHandler = async (c: Context) => {
  try {
    const body = await c.req.json<{ user: string; content: string }>()

    if (!body.user || !body.content) {
      return c.json({ error: 'user y content son requeridos' }, 400)
    }

    // Llamar a la capa de servicio
    const result = await createTweet(c.env, body)

    return c.json(result, 200)
  } catch (err: any) {
    console.error('❌ Error en tweetHandler:', err)
    return c.json({ error: 'Error interno del servidor' }, 500)
  }
}
