# 🧠 Stack Tecnológico — Quix Backend Challenge

Este documento resume las tecnologías elegidas para el desarrollo del PoC y las razones detrás de cada decisión.  
El objetivo es mostrar un diseño **escalable, resiliente y moderno** que refleje buenas prácticas de ingeniería backend.

---

## 🌍 Cloudflare Workers

- [Cloudflare Workers](https://developers.cloudflare.com/workers/)

**Rol:** capa de API Edge (maneja peticiones HTTP, validaciones, autenticación y encolado).

**Motivación:**
- Ejecución distribuida en más de 300 regiones (latencia mínima global).
- Escalado automático sin servidores.
- Bajo costo y alta disponibilidad.
- Soporte nativo para TypeScript y módulos ES.

**Uso en el proyecto:**
- Endpoint `/tweet` expuesto con **Hono**.
- Validación y autenticación en el borde.
- Publicación de eventos en **Cloudflare Queues**.

---

## 📬 Cloudflare Queues

- [Cloudflare Queues](https://developers.cloudflare.com/queues/)

**Rol:** motor de procesamiento asíncrono y distribución de eventos.

**Motivación:**
- Desacopla la API HTTP del procesamiento pesado.
- Permite escalar el consumo por lotes y gestionar picos de tráfico.
- Retries automáticos y soporte para **Dead Letter Queues (DLQ)**.
- Integración nativa con Workers.

**Uso en el proyecto:**
- Encolar creación de tweets, detección de menciones, actualización de timelines.
- Ejecución de tareas fuera del flujo principal (background processing).
- Retries y logging centralizados para resiliencia.

---

## 🗄️ NeonDB (Postgres Serverless)

- [NeonDB (Postgres serverless)](https://neon.tech/)

**Rol:** base de datos principal para almacenar tweets, usuarios y relaciones.

**Motivación:**
- 100 % compatible con Postgres (SQL estándar).
- Escalado serverless automático.
- Separación de almacenamiento y cómputo (paga solo por uso).
- Soporte de conexiones seguras TLS y clientes `pg`/Prisma.

**Uso en el proyecto:**
- Persistencia de tweets (`tweets` table).
- Consultas parametrizadas y seguras (sin riesgo de SQL injection).
- Preparado para sharding futuro por usuario o región.

---

## ⚙️ Hono Framework

- [Hono](https://hono.dev/)

**Rol:** microframework HTTP para Cloudflare Workers.

**Motivación:**
- Sintaxis moderna (similar a Express).
- Soporte nativo para `Request`/`Response` del estándar Web.
- Middlewares ligeros (auth, CORS, JSON parsing).
- Ideal para entornos edge (sin dependencias pesadas).

**Uso en el proyecto:**
- Definición del endpoint `/tweet`.
- Validación del payload.
- Manejo de errores centralizado.

---

## 🧩 Wrangler CLI

- [Wrangler](https://developers.cloudflare.com/workers/wrangler/)

**Rol:** herramienta oficial de Cloudflare para desarrollo, testing y despliegue.

**Motivación:**
- Permite ejecutar Workers y Queues localmente.
- Facilita la configuración (`wrangler.toml`) y binding de colas.
- Integración directa con variables de entorno (`secrets`).

**Uso en el proyecto:**
- Simulación local del flujo completo.
- Deploy en Cloudflare con un solo comando.

---

## 🧪 Vitest

- [Vitest](https://vitest.dev/)

**Rol:** framework de testing rápido y moderno.

**Motivación:**
- Compatible con ESM y TypeScript.
- Integración directa con Workers (sin configuración extra).
- Ideal para tests unitarios ligeros.

**Uso en el proyecto:**
- Validar comportamiento de `tweetHandler`.
- Pruebas de validación de payload y manejo de errores.

---

## 🧰 Herramientas adicionales

| Herramienta | Rol | Comentario |
|--------------|------|-------------|
| **Zod** | Validación de esquemas de entrada | Previene payloads inválidos antes del procesamiento |
| **jq / curl / psql** | Validación local y debugging | Útiles en scripts de validación automática |
| **Excalidraw / Mermaid** | Diagramas y documentación | Claridad visual para revisores |
| **GitHub** | Entrega final del código | Repo público con documentación limpia y scripts reproducibles |

---

## 🧠 Decisiones de arquitectura

| Área | Decisión | Justificación |
|------|-----------|----------------|
| **Modelo serverless edge** | Workers + Queues | Minimiza latencia global, reduce mantenimiento |
| **Persistencia relacional** | Postgres (NeonDB) | Estructura y consistencia para datos de usuario y timeline |
| **Procesamiento asíncrono** | Cloudflare Queues | Evita bloqueos HTTP y permite paralelismo |
| **Separación de capas** | Handlers / Services / Repositories | Favorece testing y mantenibilidad |
| **Seguridad** | JWT + validación + SQL parametrizado | Evita inyecciones y accesos indebidos |
| **Escalabilidad futura** | Sharding + cache edge | Preparado para crecimiento sin rediseñar |

---

## 🚀 Conclusión

El stack elegido combina:
- **Velocidad (Edge)**  
- **Escalabilidad (Serverless)**  
- **Simplicidad (Hono)**  
- **Robustez (Postgres)**  

Es una base sólida para evolucionar hacia una red social distribuida, moderna y de baja latencia sin comprometer mantenibilidad ni seguridad.

---

📄 *Autor: Oscar Macías*  
📅 *Octubre 2025*  
🔗 *Stack: Cloudflare Workers · Queues · NeonDB · Hono · Wrangler · Vitest*

---
