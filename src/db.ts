import { Client } from 'pg'

/**
 * Conexión a NeonDB (Postgres Serverless)
 * Usa SSL y conexiones efímeras por compatibilidad con Cloudflare Workers.
 */
export const getClient = async (connectionString: string) => {
  const client = new Client({
    connectionString,
    ssl: { rejectUnauthorized: false } // requerido por NeonDB
  })
  await client.connect()
  return client
}
