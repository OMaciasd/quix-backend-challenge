/**
 * Tipos comunes utilizados en la aplicación
 */

export interface Tweet {
  user: string
  content: string
  timestamp: string
}

export interface Env {
  DATABASE_URL: string
  TWEET_QUEUE: {
    send: (msg: any) => Promise<void>
  }
}
