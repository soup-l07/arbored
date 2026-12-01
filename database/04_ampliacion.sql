-- ============================================================
-- ArboRed - Ampliación v2 (no borra nada; solo AGREGA)
-- Ciudadanos, entregas, cuidados y seguimiento con condiciones
-- ============================================================
SET NAMES utf8mb4;
USE arbored_db;

-- Especies: no solo árboles + guía sencilla de cuidados (la capturan ustedes en la página)
ALTER TABLE especies
  ADD COLUMN tipo_planta ENUM('arbol','arbusto','cactacea','hierba','trepadora','otro') NULL AFTER nombre_comun,
  ADD COLUMN cuidado_riego VARCHAR(200) NULL,
  ADD COLUMN cuidado_luz VARCHAR(200) NULL,
  ADD COLUMN cuidado_notas VARCHAR(300) NULL;

CREATE TABLE ciudadanos (
  id_ciudadano INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(120) NOT NULL,
  apellidos VARCHAR(120) NOT NULL,
  correo VARCHAR(120) NOT NULL,
  telefono VARCHAR(20) NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  fecha_alta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_ciudadano),
  UNIQUE KEY uq_ciudadano_correo (correo)
) ENGINE=InnoDB;

CREATE TABLE entregas (                      -- un ejemplar se entrega una sola vez
  id_entrega INT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_arbol INT UNSIGNED NOT NULL,
  id_ciudadano INT UNSIGNED NOT NULL,
  id_usuario INT UNSIGNED NOT NULL,          -- integrante que realizó la entrega
  fecha_entrega DATE NOT NULL,
  observaciones VARCHAR(300) NULL,
  PRIMARY KEY (id_entrega),
  UNIQUE KEY uq_entrega_arbol (id_arbol),
  CONSTRAINT fk_ent_arbol FOREIGN KEY (id_arbol) REFERENCES arboles (id_arbol) ON DELETE CASCADE,
  CONSTRAINT fk_ent_ciudadano FOREIGN KEY (id_ciudadano) REFERENCES ciudadanos (id_ciudadano),
  CONSTRAINT fk_ent_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios (id_usuario)
) ENGINE=InnoDB;

-- Condiciones reportadas por el ciudadano en cada seguimiento
ALTER TABLE revisiones
  ADD COLUMN forma_plantacion ENUM('suelo','maceta','otro') NULL,
  ADD COLUMN riego ENUM('diario','cada_2_3_dias','semanal','ocasional','nunca') NULL,
  ADD COLUMN exposicion_sol ENUM('sol_directo','sombra_parcial','sombra') NULL,
  ADD COLUMN cuidado_adecuado TINYINT(1) NULL;
