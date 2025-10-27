# ⚙️ Guía de Configuración y Ejecución — Quix Backend Challenge

💪 Este documento explica paso a paso cómo levantar, probar y desplegar la aplicación **Cloudflare Workers + Queues + NeonDB** desarrollada para la prueba técnica de **Quix**.

---

## 🧠 1. Requisitos previos

| Herramienta | Versión recomendada | Propósito |
|--------------|--------------------|------------|
| **Node.js** | ≥ 20.x | Entorno de ejecución JS / TS |
| **npm** | ≥ 10.x | Gestión de dependencias |
| **Wrangler CLI** | ≥ 3.75.0 | CLI de Cloudflare para Workers y Queues |
| **Postgres / NeonDB** | Última versión | Base de datos serverless |
| **jq**, **curl**, **psql** | Opcional | Herramientas CLI de testeo y depuración |

Instala Wrangler globalmente si aún no lo tienes:

```bash
npm install -g wrangler
```

---

## 📁 2. Estructura del proyecto

```plaintext
quix-backend-challenge/
│
├── .github/
│   └── workflows/
│       └── ci.yml                 # ✅ Pipeline CI / CD
│
├── 📁 src/                       # Código fuente principal
│   ├── index.ts                   # 🧠 Entrada principal del Cloudflare Worker (Hono)
│   ├── tweetHandler.ts            # 🧠 Endpoint POST /tweet
│   ├── tweetService.ts            # 🧠 Lógica de negocio (validación, orquestación)
│   ├── tweetRepository.ts         # 🧠 Acceso a la base de datos (NeonDB / Postgres)
│   ├── queueConsumer.ts           # 🧠 Cloudflare Queue Consumer (procesamiento async)
│   ├── db.ts                      # 🧠 Configuración y conexión con NeonDB
│   └── types.ts                   # 🧠 Tipos / Interfaces globales
│
├── 📁 tests/                      # Tests unitarios y de integración
│   ├── tweetHandler.test.ts
│   └── tweetService.test.ts
│
├── 📁 docs/                       # Documentación del proyecto
│   ├── architecture.md            # 📊 Diseño arquitectónico
│   ├── diagram.png                # 📊 Diagrama de arquitectura profesional
│   └── tech-stack.md              # 📊 Explicación breve de stack y decisiones
│
├── 📁 scripts/                    # Scripts de automatización y validación
│   ├── run-and-test.sh            # ⚙️ Validación completa local
│   ├── test-local.sh              # ⚙️ Test rápido del endpoint
│   └── setup-db.sql               # ⚙️ Script SQL inicial para crear tabla `tweets`
│
├── 🧩 wrangler.toml               # ✓ Configuración del entorno Cloudflare
├── 🧩 package.json                # ✓ Dependencias y scripts NPM
├── 🧩 tsconfig.json               # ✓ Configuración TypeScript
├── 🧩 .env.example                # ✓ Variables de entorno (para local y Cloudflare)
├── 🧩 .gitignore                  # ✓ Ignora node_modules, logs.
├── 🧩 README.md                   # ✓ Guía completa para correr y probar el proyecto
└── 🧩 LICENSE                     # ✓ MIT
```

---

## 🔑 3. Configurar variables de entorno

Copia el archivo **`.env.example`** a **`.env`**:

```bash
cp .env.example .env
```

Edita las variables con tus credenciales:

```bash
DATABASE_URL=postgres://<usuario>:<contraseña>@<host_neon>/<nombre_db>
```

> **💡 Nota**: *NeonDB requiere conexiones seguras TLS, por lo que `rejectUnauthorized` debe estar en `false` en tu conexión (ya configurado en `db.ts`).*

---

## 🌐 4. Crear base de datos en NeonDB

1. 🔥 Entra a https://neon.tech/ y crea una cuenta gratuita.
2. 🔥 Crea un nuevo proyecto y copia la cadena de conexión (connection string).
3. 🔥 Ejecuta el script SQL inicial para crear la tabla de tweets:

### ▶️ Cómo ejecutarlo

*Puedes ejecutarlo desde la consola de Neon o con psql*

```bash
psql $DATABASE_URL -f scripts/setup-db.sql
```

*O directamente desde NeonDB (pestaña SQL Editor)*

```sql
\i scripts/setup-db.sql
```

---

## ⚙️ 5. Instalar dependencias

```bash
npm install
```

---

## 🚀 6. Ejecutar en entorno local

- **Inicia el entorno de desarrollo con Wrangler**:

```bash
npx wrangler dev
```

- **El servidor quedará disponible en**: http://127.0.0.1:8787

- **Prueba el endpoint**:

```bash
curl -X POST http://127.0.0.1:8787/tweet \
  -H "Content-Type: application/json" \
  -d '{"user": "oscar", "content": "Hola Quix desde Cloudflare!"}'
```

- **Respuesta esperada**: *{ "message": "Tweet enqueued successfully" }*

### Instalaciones recomendadas para que compile sin problemas

- **🧩 Ejecuta esto si aún no tienes los tipos y dependencias base**:

```bash
npm install -D typescript @cloudflare/workers-types vitest
```

- **✅ Para validar que `tsconfig.json` funciona:**:

```bash
npx tsc --noEmit
```

**Deberías ve**r: *✨ No errors found.*

---

## 📬 7. Verificar funcionamiento de la cola

- En modo local, Wrangler simula Cloudflare Queues.

- **Para validar que la cola funciona, revisa el log de consola — deberías ver algo como**: *✅ Tweet processed: { user: "oscar", content: "Hola Quix desde Cloudflare!" }*

---

## 🧮 8. Verificar persistencia en la base de datos

- **Conéctate a NeonDB o Postgres y ejecuta**:

```bash
psql $DATABASE_URL -c "SELECT user_id, content, created_at FROM tweets ORDER BY created_at DESC LIMIT 3;"
```

*Deberías ver el tweet insertado.*

---

## 🧪 9. Correr tests unitarios

- **Vitest** – pruebas unitarias rápidas y cobertura integrada.

- **Scripts configurados en `package.json`**:

  ```bash
  npm run check   # Verifica TypeScript
  npm test        # Ejecuta tests unitarios
  ```

*Los tests utilizan Vitest y cubren la validación del handler *`/tweet`*.*

- **🧩 Mocks de Cloudflare env**: Los test no dependen de la infraestructura real
- **⚙️ Cobertura de errores**: Se validan casos 200, 400 y 500
- **🧠 Tipado fuerte (TS)**: Evita errores por contextos mal definidos
- **📊 Coverage report (HTML)**: Genera informe de cobertura automática
- **⚡️ Integración con CI/CD**: Puedes ejecutar en GitHub Actions antes de subir cambios y enfoque DevOps.

---

## 🧰 10. Validación automática

- **⭐ Ejecuta el script completo que valida todo el flujo**:

```bash
./scripts/run-and-test.sh
```

**Esto**:

- ✅ Instala dependencias
- ✅ Levanta el Worker
- ✅ Ejecuta una solicitud /tweet
- ✅ Verifica la DB
- ✅ Corre tests
- 🚫 Detiene el proceso

---

## ☁️ 11. Despliegue en Cloudflare

**1. Autentícate**:

```bash
npx wrangler login
```

**2. Publica el Worker**:

```bash
npx wrangler deploy
```

**3. Publica el consumidor de la cola (si se configura)**:

```bash
npx wrangler queues consumer deploy src/queueConsumer.ts
```

**4. Obtén la URL final del Worker (Cloudflare te la mostrará en consola).**

---

## 🧠 12. Solución de problemas

| Error | Causa posible | Solución |
|--------------|--------------------|------------|
| **ECONNREFUSED** | DB no accesible | Verifica la URL y credenciales de NeonDB |
| **SSL error** | Conexión no segura | Habilita ssl: `{ rejectUnauthorized: false }` |
| **Queue not found** | Falta binding en `wrangler.toml` | Asegúrate de definir `TWEET_QUEUE` |
| **Missing user or content** | Payload inválido | Asegura `user` y `content` en el JSON |
| **TypeError: fetch failed** | Worker no inició | Verifica `npx wrangler dev` sin errores |

---

## 🧩 13. Despliegue controlado y evolución

**Para mantener la solución escalable y mantenible**:

- Versionar API (`/v1/tweet`, `/v2/tweet`).
- Mantener handlers delgados (solo validación + encolado).
- Migrar servicios intensivos a microservicios separados.
- Implementar Cloudflare KV para cache de timelines.
- Añadir observabilidad (Sentry, Datadog o Cloudflare Logs).

---

## 📄 14. Recursos útiles

- [Docs oficiales Cloudflare Workers](https://developers.cloudflare.com/workers/)
- [Docs Cloudflare Queues](https://developers.cloudflare.com/queues/)
- [NeonDB Docs](https://neon.com/docs/introduction)
- [Hono Framework](https://hono.dev/)
- [Wrangler CLI](https://developers.cloudflare.com/workers/wrangler/)

---

📄 *Autor: Oscar Macías*  
📅 *Octubre 2025*  
🔗 *Stack: Cloudflare Workers · Queues · NeonDB · Hono · Wrangler · Vitest*

---
