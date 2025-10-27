import { insertTweet } from './tweetRepository'

/**
 * Lógica de negocio para la creación de tweets.
 * Se encarga de validar y orquestar el flujo:
 *  1. Encola la tarea en Cloudflare Queue.
 *  2. Persiste el tweet (opcionalmente) en NeonDB.
 */
export const createTweet = async (env: any, data: { user: string; content: string }) => {
  const tweet = {
    user: data.user,
    content: data.content,
    timestamp: new Date().toISOString()
  }

  // Encolar el mensaje para procesamiento asíncrono
  await env.TWEET_QUEUE.send(tweet)

  // Opción: persistir directamente (descomentar si quieres write-on-producer)
  // await insertTweet(env, tweet)

  return {
    message: 'Tweet encolado correctamente ✅',
    tweet
  }
}
