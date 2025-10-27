import { insertTweet } from './tweetRepository'

/**
 * Cloudflare Queue Worker — procesamiento asíncrono
 * Cada mensaje representa un tweet encolado desde el Worker HTTP.
 */
export default {
  async queue(batch: any, env: any) {
    for (const msg of batch.messages) {
      try {
        console.log('📥 Procesando tweet desde la cola:', msg.body)
        await insertTweet(env, msg.body)
        console.log('✅ Tweet persistido en NeonDB')
      } catch (err) {
        console.error('❌ Error procesando mensaje de la cola:', err)
        throw err // Cloudflare reintenta automáticamente
      }
    }
  }
}
