-- ============================================================
-- ArboRed - Actualizaciones v4 (maestra Aide, 1 dic 2026)
-- Solo AGREGA o actualiza; no borra nada.
--   - Tabla lotes (registro por lote) + id_lote en arboles
--   - Baja lógica: columna activo en especies, arboles,
--     campanas y sitios (ciudadanos ya la tenía; organizaciones
--     ya tiene su propia columna `activa`)
--   - Tipos de organización aliada (catálogo)
--   - Vistas actualizadas para no contar ejemplares dados de baja
-- Ejecutar DESPUÉS de import-01, 02, 03 y 04, contra la base
-- de ArboRed (en Railway: pegar en la consola de MySQL).
-- Sin USE y sin DELIMITER (listo para la consola de Railway).
-- ============================================================
SET NAMES utf8mb4;

-- --------------------------------------------------------
-- 1) Lotes: un lote de una campaña trae N ejemplares de una
--    especie, con fecha de llegada y fecha de entrega.
--    id_campana es NULL cuando el lote no viene de una campaña
--    registrada (la tabla campanas empieza vacía).
-- --------------------------------------------------------
CREATE TABLE lotes (
  id_lote INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_campana SMALLINT UNSIGNED NULL,
  id_especie SMALLINT UNSIGNED NOT NULL,
  cantidad SMALLINT UNSIGNED NOT NULL,
  fecha_llegada DATE NOT NULL,
  fecha_entrega DATE NULL,
  notas VARCHAR(300) NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id_lote),
  CONSTRAINT fk_lote_campana FOREIGN KEY (id_campana) REFERENCES campanas (id_campana) ON DELETE SET NULL,
  CONSTRAINT fk_lote_especie FOREIGN KEY (id_especie) REFERENCES especies (id_especie)
) ENGINE=InnoDB;

-- Cada ejemplar puede pertenecer a un lote (NULL = registro individual)
ALTER TABLE arboles
  ADD COLUMN id_lote INT UNSIGNED NULL AFTER id_campana,
  ADD CONSTRAINT fk_arb_lote FOREIGN KEY (id_lote) REFERENCES lotes (id_lote) ON DELETE SET NULL;

-- --------------------------------------------------------
-- 2) Baja lógica (nunca borrado bruto): los registros dados
--    de baja quedan en la base (activo = 0) y ya no aparecen
--    en los listados de la página.
-- --------------------------------------------------------
ALTER TABLE especies ADD COLUMN activo TINYINT(1) NOT NULL DEFAULT 1;
ALTER TABLE arboles ADD COLUMN activo TINYINT(1) NOT NULL DEFAULT 1;
ALTER TABLE campanas ADD COLUMN activo TINYINT(1) NOT NULL DEFAULT 1;
ALTER TABLE sitios ADD COLUMN activo TINYINT(1) NOT NULL DEFAULT 1;
-- ciudadanos ya tiene activo (alta/baja) y organizaciones ya
-- tiene su columna `activa`; no se tocan.

-- --------------------------------------------------------
-- 3) Tipos de organización aliada (catálogo)
-- --------------------------------------------------------
INSERT IGNORE INTO tipos_organizacion (id_tipo_organizacion, nombre) VALUES
(1, 'Empresa'),
(2, 'ONG / Asociación civil'),
(3, 'Institución educativa'),
(4, 'Dependencia de gobierno');

-- --------------------------------------------------------
-- 4) Vistas: no contar ejemplares dados de baja (activo = 0)
-- --------------------------------------------------------
CREATE OR REPLACE VIEW v_supervivencia_especie AS
SELECT e.id_especie AS id_especie, e.nombre_comun AS nombre_comun,
  COUNT(a.id_arbol) AS plantados, COALESCE(SUM(es.esta_vivo),0) AS vivos,
  ROUND(((100 * SUM(es.esta_vivo)) / NULLIF(COUNT(a.id_arbol),0)),1) AS supervivencia_pct
FROM ((especies e LEFT JOIN arboles a ON ((a.id_especie = e.id_especie) AND a.activo = 1))
  LEFT JOIN estados_salud es ON ((es.id_estado = a.id_estado_actual)))
GROUP BY e.id_especie, e.nombre_comun;

CREATE OR REPLACE VIEW v_arboles_detalle AS
SELECT a.id_arbol AS id_arbol, a.codigo AS codigo, e.nombre_comun AS nombre_comun,
  e.nombre_cientifico AS nombre_cientifico, m.nombre AS municipio, c.nombre AS campana,
  es.nombre AS estado, es.esta_vivo AS esta_vivo, a.fecha_plantacion AS fecha_plantacion
FROM arboles a
  JOIN especies e ON (e.id_especie = a.id_especie)
  JOIN municipios m ON (m.id_municipio = a.id_municipio)
  JOIN estados_salud es ON (es.id_estado = a.id_estado_actual)
  LEFT JOIN campanas c ON (c.id_campana = a.id_campana)
WHERE a.activo = 1;
