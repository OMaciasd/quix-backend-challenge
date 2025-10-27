# 🧠 Arquitectura de la Aplicación — Quix Backend Challenge

## 1. Resumen General

Esta solución implementa un **clon minimalista de Twitter (X)** orientado a demostrar principios de **arquitectura moderna, escalabilidad y resiliencia** usando tecnologías **serverless edge-first**.

El diseño se centra en tres componentes principales:

| Componente | Tecnología | Rol |
|-------------|-------------|-----|
| API Edge | **Cloudflare Workers + Hono** | Recibe solicitudes HTTP, valida y encola tareas |
| Procesamiento asíncrono | **Cloudflare Queues** | Maneja eventos de tweets en background |
| Persistencia | **NeonDB (Postgres serverless)** | Almacena tweets, usuarios y metadatos |

---

## 2. Diagrama de Arquitectura

![Arquitectura general](./diagram.png)

**📌 Flujo principal de creación de Tweet**:

1. 💡 El cliente (web/móvil) envía `POST /tweet`.
2. 💡 El **Cloudflare Worker (Hono)** valida la entrada y la autenticación (JWT).
3. 💡 El Worker encola la tarea en **Cloudflare Queues** con los datos del tweet.
4. 💡 El **Queue Worker** consume los mensajes, los procesa y guarda en **NeonDB**.
5. 💡 El sistema puede publicar eventos secundarios (notificaciones, menciones, timeline).

---

## 🧱 3. Capas de la Aplicación

La aplicación sigue una arquitectura **por capas desacopladas**:

| Capa | Descripción | Ejemplo |
|------|--------------|----------|
| **Handlers** | Entradas HTTP (Cloudflare Workers + Hono) | `/tweet` |
| **Services** | Lógica de negocio, validaciones, orquestación | `tweetService.ts` |
| **Repositories** | Acceso y persistencia a NeonDB | `tweetRepository.ts` |
| **Workers** | Procesamiento en background (colas) | `queueConsumer.ts` |
| **Models/Types** | Estructuras de datos compartidas | `types.ts` |

Esto permite **mantenibilidad**, **testing independiente** y **escalado modular**.

---

## 4. Escalabilidad y Rendimiento

- **Cloudflare Workers**: se ejecutan en el edge globalmente, escalan horizontalmente por demanda.
- **Cloudflare Queues**: desacoplan tareas pesadas del flujo HTTP (indexación, notificaciones).
- **NeonDB**:
  - Serverless autoscaling.
  - Posibilidad de **sharding por usuario o región**.
- **Caching**: uso opcional de Cloudflare KV o D1 para timelines recientes o tweets populares.
- **Read replicas** para alta concurrencia.

---

## 5. Seguridad

- **Autenticación**: JWT firmado con RS256 (verificado en edge).
- **Autorización**: control por claims (ej. `sub`, `role`).
- **Validación de entrada**: `Zod` o validadores personalizados.
- **Prevención de inyecciones SQL**: consultas parametrizadas (`pg`/`prisma`).
- **Protección de endpoints**:
  - Rate limit por IP/usuario.
  - Restricción CORS.
- **Secrets** almacenados como variables seguras en Cloudflare.

---

## 6. Resiliencia y Observabilidad

- **Retries automáticos** y **dead-letter queues (DLQ)** en Cloudflare Queues.
- **Logs estructurados** (JSON) → exportables a Sentry o Datadog.
- **Monitoreo**: Workers Analytics Engine o integración OpenTelemetry.
- **Circuit breaker** para llamadas externas.
- **Fallbacks** a cache si NeonDB no responde.

---

## 7. Gestión de errores y control de versiones

- Middleware global de manejo de errores en Hono.
- Respuestas uniformes con código + mensaje.
- Versionamiento de API (`/v1/tweet`) para evolución sin ruptura.
- Migraciones gestionadas con Prisma o SQL plano versionado.

---

## 8. Futuras mejoras

- Integrar **sistema de timeline (fan-out/fan-in)**.
- Microservicios separados para:
  - notificaciones,
  - búsqueda,
  - análisis.
- Implementar **event sourcing** para auditoría.
- Cache distribuido con Cloudflare KV o Redis externo.
- Autenticación federada (OAuth2 / SSO).

---

## 9. Conclusión

La arquitectura combina **simplicidad + escalabilidad real**.  
Permite manejar un gran volumen de tráfico distribuido sin infraestructura propia, aprovechando el edge global de Cloudflare y el modelo serverless de NeonDB.

---

📄 *Autor: Oscar Macías*  
📅 *Octubre 2025*  
🔗 *Stack: Cloudflare Workers · Hono · Cloudflare Queues · NeonDB (Postgres)*

---
