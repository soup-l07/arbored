-- ============================================================
-- ArboRed - Actualizaciones v5 (1 dic 2026)
-- Solo AGREGA o actualiza; no borra nada.
--   - Municipio El Marqués (id 2): hace falta para el código
--     automático de ejemplar (iniciales EM; ejemplo: segunda
--     Bugambilia en El Marqués -> 602-EM). Clave INEGI
--     geoestadística 22009 -> clave_inegi '009'.
--   - Rol "Campaña" (id 2): lo usan los usuarios de campaña
--     (aliados); los administradores siguen siendo rol 1.
-- No hace falta ninguna columna nueva ni ningún índice nuevo:
-- usuarios.id_organizacion y campanas.id_organizacion ya
-- existen desde la base; arboles.codigo ya es UNIQUE y
-- arboles.id_especie ya tiene índice.
-- Idempotente: se puede pegar dos veces sin duplicar nada.
-- Ejecutar DESPUÉS de import-01 a import-05, contra la base
-- de ArboRed (en Railway: pegar en la consola de MySQL).
-- Sin USE y sin DELIMITER (listo para la consola de Railway).
-- ============================================================
SET NAMES utf8mb4;

INSERT INTO municipios (id_municipio, id_region, clave_inegi, nombre)
VALUES (2, NULL, '009', 'El Marqués')
ON DUPLICATE KEY UPDATE nombre = 'El Marqués', clave_inegi = '009';

INSERT INTO roles (id_rol, nombre, descripcion)
VALUES (2, 'Campaña', 'Usuario de campaña aliada: solo ve los datos de su organización')
ON DUPLICATE KEY UPDATE nombre = 'Campaña', descripcion = 'Usuario de campaña aliada: solo ve los datos de su organización';
