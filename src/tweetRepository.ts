import { getClient } from './db'

/**
 * Capa de persistencia: maneja inserciones y consultas a NeonDB/Postgres
 */
export const insertTweet = async (env: any, tweet: { user: string; content: string; timestamp: string }) => {
  const client = await getClient(env.DATABASE_URL)
  try {
    await client.query(
      'INSERT INTO tweets (user_id, content, created_at) VALUES ($1, $2, $3)',
      [tweet.user, tweet.content, tweet.timestamp]
    )
  } finally {
    await client.end()
  }
}
