import { Hono } from 'hono'
import { tweetHandler } from './tweetHandler'

const app = new Hono()

// Ruta principal
app.get('/', (c) => c.text('🚀 Quix Backend Challenge - Worker activo'))

// Endpoint POST /tweet
app.post('/tweet', tweetHandler)

export default app
