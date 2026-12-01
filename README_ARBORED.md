# ArboRed v3 — página + base de datos conectadas

## Qué trae este zip
- `database/01_base.sql` — tu base original (arbored_db_1.sql).
- `database/04_ampliacion.sql` — SOLO AGREGA, no borra nada:
  - Tabla `ciudadanos`: nombre(s), **apellidos**, correo (único), teléfono, activo (alta/baja), fecha_alta.
  - Tabla `entregas`: quién se llevó cada ejemplar (`id_ciudadano`), qué integrante lo entregó (`id_usuario`), fecha. `UNIQUE(id_arbol)` = cada ejemplar se entrega una sola vez.
  - En `especies`: guía de cuidados (riego, luz, notas) + tipo de planta.
  - En `revisiones` (seguimientos): cómo la plantó (`forma_plantacion`: suelo/maceta/otro), cada cuánto riega (`riego`), cuánto sol recibe (`exposicion_sol`) y si el cuidado fue adecuado (`cuidado_adecuado`).
  - La tabla `fotos` ya existía (`fotos_revision`): la foto de la entrega se guarda como la primera revisión y cada seguimiento puede traer una foto nueva.
- `web/server.js` + `web/public/index.html` — API y página ya conectadas (login, panel, ejemplares, entregas con foto, seguimiento, ciudadanos con alta/baja, especies).
- `docker-compose.yml` — MySQL 8 + phpMyAdmin (puerto 8081) + web (puerto 3000).

## En tu compu (para la clase, rápido)
1. Instala Docker Desktop.
2. Crea un archivo `.env` junto al `docker-compose.yml` con:
   ```
   MYSQL_ROOT_PASSWORD=una-clave-fuerte
   MYSQL_USER=arbored
   MYSQL_PASSWORD=otra-clave-fuerte
   SESSION_SECRET=una-frase-larga-aleatoria
   ```
3. `docker compose up -d --build` (la primera vez crea la base: 01_base.sql y luego 04_ampliacion.sql).
4. Abre http://localhost:3000 e inicia sesión con tu correo UPQ (los usuarios ya están en la base).
5. phpMyAdmin: http://localhost:8081 (usuario root).

OJO: si la base ya existía con datos, NO borres el volumen `arbored_data`; aplica el 04 a mano en phpMyAdmin (pestaña SQL).

## Para que cualquier persona entre con un enlace (recomendado: Railway)
1. Sube este proyecto a GitHub (repo privado o público).
2. En https://railway.app crea un proyecto → "Deploy from GitHub repo" y elige el repo.
3. Agrega un servicio MySQL (New → Database → MySQL) en el mismo proyecto.
4. En el servicio web, en Variables, pon: `DB_HOST`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` con los datos que Railway muestra en el MySQL (pestaña Variables → Reference), más `SESSION_SECRET`.
   Railway ya pone un `PORT`; el servidor escucha en el 3000, así que agrega también `PORT=3000` o ajusta el `listen` a `process.env.PORT`.
5. En el MySQL de Railway importa `database/01_base.sql` y luego `database/04_ampliacion.sql` (desde la pestaña Data o con MySQL Workbench/phpMyAdmin conectado).
6. En Settings → Networking genera el dominio público y compártelo: cualquiera con el enlace entra (con su usuario y contraseña).

Alternativa rápida solo para la demo del jueves: desde tu laptop con Docker corriendo, `cloudflared tunnel --url http://localhost:3000` (o ngrok) te da un enlace temporal; se apaga cuando cierras la laptop.
