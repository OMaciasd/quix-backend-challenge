-- ==========================================================
-- 🧠 Quix Backend Challenge
-- Script de inicialización de base de datos - Oscar Macías
-- Base: NeonDB / PostgreSQL
-- ==========================================================

-- ==========================================================
-- 1️⃣ Creación de esquema (opcional)
-- ==========================================================
CREATE SCHEMA IF NOT EXISTS quix;

SET search_path TO quix;

-- ==========================================================
-- 2️⃣ Tabla principal: tweets
-- ==========================================================
CREATE TABLE IF NOT EXISTS tweets (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id TEXT NOT NULL,
  content TEXT NOT NULL CHECK (length(content) <= 280),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

COMMENT ON TABLE tweets IS 'Tabla que almacena los tweets creados por los usuarios.';

-- Índices
CREATE INDEX IF NOT EXISTS idx_tweets_user_id ON tweets (user_id);
CREATE INDEX IF NOT EXISTS idx_tweets_created_at ON tweets (created_at DESC);

-- Trigger opcional para actualización de timestamp
CREATE OR REPLACE FUNCTION update_tweet_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_update_tweet_timestamp ON tweets;
CREATE TRIGGER trg_update_tweet_timestamp
BEFORE UPDATE ON tweets
FOR EACH ROW
EXECUTE PROCEDURE update_tweet_timestamp();

-- ==========================================================
-- 3️⃣ Tabla de usuarios (simple para demo)
-- ==========================================================
CREATE TABLE IF NOT EXISTS users (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE,
  created_at TIMESTAMPTZ DEFAULT now()
);

COMMENT ON TABLE users IS 'Usuarios del sistema para autenticación básica.';

-- ==========================================================
-- 4️⃣ Datos de ejemplo (opcional)
-- ==========================================================
INSERT INTO users (username, email)
VALUES
  ('oscar', 'oscar@example.com'),
  ('admin', 'admin@example.com')
ON CONFLICT (username) DO NOTHING;

INSERT INTO tweets (user_id, content)
VALUES
  ('oscar', 'Bienvenido a Quix Backend Challenge 💡'),
  ('admin', 'Tweet de prueba inicial en el entorno de desarrollo.')
ON CONFLICT DO NOTHING;

-- ==========================================================
-- 5️⃣ Verificación final
-- ==========================================================
SELECT COUNT(*) AS total_tweets FROM tweets;
SELECT COUNT(*) AS total_users FROM users;

-- ==========================================================
-- ✅ Fin del script
-- ==========================================================
