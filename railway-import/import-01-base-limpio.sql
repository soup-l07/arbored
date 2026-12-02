CREATE TABLE `arboles` (
  `id_arbol` int UNSIGNED NOT NULL,
  `codigo` varchar(20) NOT NULL,
  `id_especie` smallint UNSIGNED NOT NULL,
  `id_campana` smallint UNSIGNED DEFAULT NULL,
  `id_municipio` smallint UNSIGNED NOT NULL,
  `id_estado_actual` tinyint UNSIGNED NOT NULL,
  `fecha_plantacion` date NOT NULL,
  `etapa_crecimiento_inicial` enum('plantula','juvenil','adulto') DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `campanas` (
  `id_campana` smallint UNSIGNED NOT NULL,
  `id_sitio` smallint UNSIGNED NOT NULL,
  `id_organizacion` smallint UNSIGNED NOT NULL,
  `id_responsable` int UNSIGNED NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `fecha_campana` date NOT NULL,
  `meta_arboles` smallint UNSIGNED DEFAULT NULL,
  `estatus` enum('planeada','en_proceso','finalizada') NOT NULL DEFAULT 'planeada'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `clima_sitio` (
  `id_clima` int UNSIGNED NOT NULL,
  `id_sitio` smallint UNSIGNED NOT NULL,
  `anio` smallint UNSIGNED NOT NULL,
  `temp_media_c` decimal(4,1) DEFAULT NULL,
  `precipitacion_anual_mm` smallint UNSIGNED DEFAULT NULL,
  `fuente` varchar(120) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `especies` (
  `id_especie` smallint UNSIGNED NOT NULL,
  `id_familia` smallint UNSIGNED DEFAULT NULL,
  `nombre_cientifico` varchar(120) DEFAULT NULL,
  `nombre_comun` varchar(100) NOT NULL,
  `altitud_min_m` smallint UNSIGNED DEFAULT NULL,
  `altitud_max_m` smallint UNSIGNED DEFAULT NULL,
  `precipitacion_min_mm` smallint UNSIGNED DEFAULT NULL,
  `precipitacion_max_mm` smallint UNSIGNED DEFAULT NULL,
  `tasa_crecimiento` enum('lenta','media','rapida') DEFAULT NULL,
  `co2_kg_anual` decimal(6,2) DEFAULT NULL
) ;

INSERT INTO `especies` (`id_especie`, `id_familia`, `nombre_cientifico`, `nombre_comun`, `altitud_min_m`, `altitud_max_m`, `precipitacion_min_mm`, `precipitacion_max_mm`, `tasa_crecimiento`, `co2_kg_anual`) VALUES
(1, NULL, NULL, 'Ficus', NULL, NULL, NULL, NULL, NULL, NULL),
(2, NULL, NULL, 'Jacaranda', NULL, NULL, NULL, NULL, NULL, NULL),
(3, NULL, NULL, 'Fresno', NULL, NULL, NULL, NULL, NULL, NULL),
(4, NULL, NULL, 'Laurel de la India', NULL, NULL, NULL, NULL, NULL, NULL),
(5, NULL, NULL, 'Ciprés', NULL, NULL, NULL, NULL, NULL, NULL),
(6, NULL, NULL, 'Bugambilia', NULL, NULL, NULL, NULL, NULL, NULL),
(7, NULL, NULL, 'Tabachín', NULL, NULL, NULL, NULL, NULL, NULL),
(8, NULL, NULL, 'Trueno común', NULL, NULL, NULL, NULL, NULL, NULL),
(9, NULL, NULL, 'Eucalipto', NULL, NULL, NULL, NULL, NULL, NULL),
(10, NULL, NULL, 'Casuarina', NULL, NULL, NULL, NULL, NULL, NULL);

CREATE TABLE `especies_municipio` (
  `id_especie` smallint UNSIGNED NOT NULL,
  `id_municipio` smallint UNSIGNED NOT NULL,
  `id_especie_municipio` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `especies_suelo` (
  `id_especie` smallint UNSIGNED NOT NULL,
  `id_tipo_suelo` tinyint UNSIGNED NOT NULL,
  `id_especies_suelo` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `estados_salud` (
  `id_estado` tinyint UNSIGNED NOT NULL,
  `nombre` varchar(30) NOT NULL,
  `color_hex` char(7) NOT NULL,
  `esta_vivo` tinyint(1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `estados_salud` (`id_estado`, `nombre`, `color_hex`, `esta_vivo`) VALUES
(1, 'Sano', '#4CAF50', 1),
(2, 'Enfermo', '#E9A825', 1),
(3, 'Muerto', '#B3402F', 0);

CREATE TABLE `familias_botanicas` (
  `id_familia` smallint UNSIGNED NOT NULL,
  `nombre` varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `fotos_revision` (
  `id_foto` int UNSIGNED NOT NULL,
  `id_revision` int UNSIGNED NOT NULL,
  `ruta_archivo` varchar(255) NOT NULL,
  `fecha_subida` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `descripcion` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `municipios` (
  `id_municipio` smallint UNSIGNED NOT NULL,
  `id_region` tinyint UNSIGNED DEFAULT NULL,
  `clave_inegi` char(3) DEFAULT NULL,
  `nombre` varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `municipios` (`id_municipio`, `id_region`, `clave_inegi`, `nombre`) VALUES
(1, NULL, NULL, 'Querétaro');

CREATE TABLE `organizaciones` (
  `id_organizacion` smallint UNSIGNED NOT NULL,
  `id_tipo_organizacion` tinyint UNSIGNED NOT NULL,
  `id_municipio` smallint UNSIGNED NOT NULL,
  `nombre` varchar(120) NOT NULL,
  `correo_contacto` varchar(120) DEFAULT NULL,
  `telefono` varchar(20) DEFAULT NULL,
  `activa` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `participantes_campana` (
  `id_campana` smallint UNSIGNED NOT NULL,
  `id_usuario` int UNSIGNED NOT NULL,
  `horas_voluntariado` decimal(5,1) NOT NULL DEFAULT '0.0',
  `id_participantes_campana` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `regiones_ecologicas` (
  `id_region` tinyint UNSIGNED NOT NULL,
  `nombre` varchar(80) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `revisiones` (
  `id_revision` int UNSIGNED NOT NULL,
  `id_arbol` int UNSIGNED NOT NULL,
  `id_usuario` int UNSIGNED NOT NULL,
  `id_estado` tinyint UNSIGNED NOT NULL,
  `fecha_revision` date NOT NULL,
  `etapa_crecimiento` enum('plantula','juvenil','adulto') DEFAULT NULL,
  `observaciones` varchar(500) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `roles` (
  `id_rol` tinyint UNSIGNED NOT NULL,
  `nombre` varchar(40) NOT NULL,
  `descripcion` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `roles` (`id_rol`, `nombre`, `descripcion`) VALUES
(1, 'Administrador', 'Acceso completo a ArboRed');

CREATE TABLE `sitios` (
  `id_sitio` smallint UNSIGNED NOT NULL,
  `id_municipio` smallint UNSIGNED NOT NULL,
  `id_tipo_suelo` tinyint UNSIGNED DEFAULT NULL,
  `id_uso_suelo` tinyint UNSIGNED DEFAULT NULL,
  `nombre` varchar(120) NOT NULL,
  `descripcion` text,
  `superficie_ha` decimal(10,2) NOT NULL,
  `latitud` decimal(9,6) DEFAULT NULL,
  `longitud` decimal(9,6) DEFAULT NULL,
  `altitud_m` smallint UNSIGNED DEFAULT NULL
) ;

INSERT INTO `sitios` (`id_sitio`, `id_municipio`, `id_tipo_suelo`, `id_uso_suelo`, `nombre`, `descripcion`, `superficie_ha`, `latitud`, `longitud`, `altitud_m`) VALUES
(1, 1, NULL, NULL, 'Bordo Benito Juárez', 'Delegación: Epigmenio González Flores. Categoría: Zona de preservación ecológica - Parque interurbano. Ámbito: Estatal. Representa 0.1 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 27.60, NULL, NULL, NULL),
(2, 1, NULL, NULL, 'Cañada Juriquilla', 'Delegación: Santa Rosa Jáuregui. Categoría: Zona de preservación ecológica - Parque intraurbano. Ámbito: Municipal. Representa 0.1 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 22.10, NULL, NULL, NULL),
(3, 1, NULL, NULL, 'Cerro de las Campanas', 'Delegación: Centro Histórico. Categoría: Parque Nacional. Ámbito: Federal. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 3.80, NULL, NULL, NULL),
(4, 1, NULL, NULL, 'Cerro Grande', 'Delegación: Santa Rosa Jáuregui. Categoría: Zona de preservación ecológica - Parque intraurbano. Ámbito: Municipal. Representa 14.3 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 2989.20, NULL, NULL, NULL),
(5, 1, NULL, NULL, 'El Cimatario', 'Delegación: Josefa Vergara y Hernández. Categoría: Parque Nacional. Ámbito: Federal. Representa 3.7 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 761.30, NULL, NULL, NULL),
(6, 1, NULL, NULL, 'El Tángano', 'Categoría: Zona sujeta a conservación ecológica. Ámbito: Estatal. Representa 0.6 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 114.18, NULL, NULL, NULL),
(7, 1, NULL, NULL, 'Jurica Poniente', 'Delegación: Félix Osores Sotomayor. Categoría: Zona de preservación ecológica - Parque intraurbano. Ámbito: Municipal. Representa 1.1 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 224.10, NULL, NULL, NULL),
(8, 1, NULL, NULL, 'Montenegro', 'Delegación: Santa Rosa Jáuregui. Categoría: Zona de reserva ecológica. Ámbito: Estatal. Representa 2.6 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 547.40, NULL, NULL, NULL),
(9, 1, NULL, NULL, 'Sierra El Raspiño', 'Categoría: Zona de preservación ecológica - Parque intraurbano. Ámbito: Municipal. Representa 19.7 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 4104.20, NULL, NULL, NULL),
(10, 1, NULL, NULL, 'Zona Occidental de Microcuencas', 'Delegación: Santa Rosa Jáuregui y Felipe Carrillo Puerto. Categoría: Zona sujeta a conservación ecológica. Ámbito: Municipal. Representa 57.8 % de la superficie de áreas naturales protegidas. Fuente: PMD 2018-2021 y Anuario Económico Municipal 2018, citados en Municipio de Querétaro, Programa de Biodiversidad 2021-2024 (Biodiversidad.pdf).', 12043.10, NULL, NULL, NULL);

CREATE TABLE `tipos_organizacion` (
  `id_tipo_organizacion` tinyint UNSIGNED NOT NULL,
  `nombre` varchar(60) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `tipos_suelo` (
  `id_tipo_suelo` tinyint UNSIGNED NOT NULL,
  `nombre` varchar(60) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `retencion_agua` enum('baja','media','alta') DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `usos_suelo` (
  `id_uso_suelo` tinyint UNSIGNED NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `descripcion` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `usos_suelo` (`id_uso_suelo`, `nombre`, `descripcion`) VALUES
(1, 'Agricultura de riego', 'Superficie: 4398.07 ha (6.37 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(2, 'Agricultura de temporal', 'Superficie: 16275.03 ha (23.58 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(3, 'Área sin vegetación aparente', 'Superficie: 3359.78 ha (4.87 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(4, 'Asentamiento humano', 'Superficie: 16293.45 ha (23.61 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(5, 'Bosque inducido', 'Superficie: 337.05 ha (0.49 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(6, 'Cuerpo de agua', 'Superficie: 482.95 ha (0.7 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(7, 'Pastizal inducido', 'Superficie: 2962.48 ha (4.29 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(8, 'Selva baja caducifolia', 'Superficie: 5896.3 ha (8.5 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(9, 'Vegetación secundaria arbustiva de selva baja caducifolia', 'Superficie: 5993.82 ha (8.69 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(10, 'Vegetación secundaria arbustiva de matorral crasicaule', 'Superficie: 5536.33 ha (8.02 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(11, 'Vegetación secundaria herbácea de matorral crasicaule', 'Superficie: 6396.07 ha (9.27 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.'),
(12, 'Vegetación secundaria arbustiva de bosque de Quercus', 'Superficie: 1076.42 ha (1.56 % del territorio del Municipio de Querétaro). Fuente: Inventario Forestal Municipal 2015, citado en Municipio de Querétaro, Programa de Biodiversidad 2021-2024.');

CREATE TABLE `usuarios` (
  `id_usuario` int UNSIGNED NOT NULL,
  `id_rol` tinyint UNSIGNED NOT NULL,
  `id_organizacion` smallint UNSIGNED DEFAULT NULL,
  `nombre` varchar(60) NOT NULL,
  `apellidos` varchar(80) NOT NULL,
  `correo` varchar(120) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `activo` tinyint(1) NOT NULL DEFAULT '1',
  `fecha_registro` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `usuarios` (`id_usuario`, `id_rol`, `id_organizacion`, `nombre`, `apellidos`, `correo`, `password_hash`, `activo`, `fecha_registro`) VALUES
(1, 1, NULL, 'Emiliano', 'Rivas de la Vega', '125053518@upq.edu.mx', '$2b$10$8H5p.ycpuuR59NXd4znuWO5OQvGF.vyprmy7qw2K3dleU/Swa5pc2', 1, '2026-11-20 00:00:00'),
(2, 1, NULL, 'Sophia', 'Ledesma Ambriz', '125052768@upq.edu.mx', '$2b$10$bnZ3nH3aM8OjK3eWFZqagOMULyrxUSRpK41aMBzDcvF60miLhXzCS', 1, '2026-11-20 00:00:00'),
(3, 1, NULL, 'Juan Daniel', 'Banda Correa', '125055167@upq.edu.mx', '$2b$10$ADGzLDK8cD4IGgLgVjg/UOt/9ofRtx5qFUWG74J3ER0EvAMtCGX6.', 1, '2026-11-20 00:00:00'),
(4, 1, NULL, 'Joel', 'Morales Delgado', '125054301@upq.edu.mx', '$2b$10$b36MnE0FaQ7pX5Qvt9aL.ehli0DO9NEfzO3v4JiE5AFHsrEwauu/2', 1, '2026-11-20 00:00:00');

CREATE TABLE `v_arboles_detalle` (
`id_arbol` int unsigned
,`codigo` varchar(20)
,`nombre_comun` varchar(100)
,`nombre_cientifico` varchar(120)
,`municipio` varchar(80)
,`campana` varchar(120)
,`estado` varchar(30)
,`esta_vivo` tinyint(1)
,`fecha_plantacion` date
);

CREATE TABLE `v_supervivencia_especie` (
`id_especie` smallint unsigned
,`nombre_comun` varchar(100)
,`plantados` bigint
,`vivos` decimal(25,0)
,`supervivencia_pct` decimal(30,1)
);

ALTER TABLE `arboles`
  ADD PRIMARY KEY (`id_arbol`),
  ADD UNIQUE KEY `uq_arbol_codigo` (`codigo`),
  ADD KEY `fk_arb_especie` (`id_especie`),
  ADD KEY `fk_arb_campana` (`id_campana`),
  ADD KEY `fk_arb_mun` (`id_municipio`),
  ADD KEY `fk_arb_estado` (`id_estado_actual`);

ALTER TABLE `campanas`
  ADD PRIMARY KEY (`id_campana`),
  ADD KEY `fk_camp_sitio` (`id_sitio`),
  ADD KEY `fk_camp_org` (`id_organizacion`),
  ADD KEY `fk_camp_resp` (`id_responsable`);

ALTER TABLE `clima_sitio`
  ADD PRIMARY KEY (`id_clima`),
  ADD UNIQUE KEY `uq_clima_sitio_anio` (`id_sitio`,`anio`);

ALTER TABLE `especies`
  ADD PRIMARY KEY (`id_especie`),
  ADD UNIQUE KEY `uq_especie_cientifico` (`nombre_cientifico`),
  ADD KEY `fk_esp_familia` (`id_familia`);

ALTER TABLE `especies_municipio`
  ADD PRIMARY KEY (`id_especie`,`id_municipio`,`id_especie_municipio`),
  ADD KEY `fk_em_municipio` (`id_municipio`);

ALTER TABLE `especies_suelo`
  ADD PRIMARY KEY (`id_especie`,`id_tipo_suelo`,`id_especies_suelo`),
  ADD KEY `fk_es_suelo` (`id_tipo_suelo`);

ALTER TABLE `estados_salud`
  ADD PRIMARY KEY (`id_estado`),
  ADD UNIQUE KEY `uq_estado_nombre` (`nombre`);

ALTER TABLE `familias_botanicas`
  ADD PRIMARY KEY (`id_familia`),
  ADD UNIQUE KEY `uq_familia_nombre` (`nombre`);

ALTER TABLE `fotos_revision`
  ADD PRIMARY KEY (`id_foto`),
  ADD KEY `fk_foto_revision` (`id_revision`);

ALTER TABLE `municipios`
  ADD PRIMARY KEY (`id_municipio`),
  ADD UNIQUE KEY `uq_mun_nombre` (`nombre`),
  ADD UNIQUE KEY `uq_mun_clave` (`clave_inegi`),
  ADD KEY `fk_mun_region` (`id_region`);

ALTER TABLE `organizaciones`
  ADD PRIMARY KEY (`id_organizacion`),
  ADD KEY `fk_org_tipo` (`id_tipo_organizacion`),
  ADD KEY `fk_org_municipio` (`id_municipio`);

ALTER TABLE `participantes_campana`
  ADD PRIMARY KEY (`id_campana`,`id_usuario`,`id_participantes_campana`),
  ADD KEY `fk_pc_usuario` (`id_usuario`);

ALTER TABLE `regiones_ecologicas`
  ADD PRIMARY KEY (`id_region`),
  ADD UNIQUE KEY `uq_region_nombre` (`nombre`);

ALTER TABLE `revisiones`
  ADD PRIMARY KEY (`id_revision`),
  ADD KEY `ix_rev_fecha` (`fecha_revision`),
  ADD KEY `fk_rev_arbol` (`id_arbol`),
  ADD KEY `fk_rev_usuario` (`id_usuario`),
  ADD KEY `fk_rev_estado` (`id_estado`);

ALTER TABLE `roles`
  ADD PRIMARY KEY (`id_rol`),
  ADD UNIQUE KEY `uq_rol_nombre` (`nombre`);

ALTER TABLE `sitios`
  ADD PRIMARY KEY (`id_sitio`),
  ADD KEY `fk_sitio_mun` (`id_municipio`),
  ADD KEY `fk_sitio_suelo` (`id_tipo_suelo`),
  ADD KEY `fk_sitio_uso` (`id_uso_suelo`);

ALTER TABLE `tipos_organizacion`
  ADD PRIMARY KEY (`id_tipo_organizacion`),
  ADD UNIQUE KEY `uq_tipoorg_nombre` (`nombre`);

ALTER TABLE `tipos_suelo`
  ADD PRIMARY KEY (`id_tipo_suelo`),
  ADD UNIQUE KEY `uq_suelo_nombre` (`nombre`);

ALTER TABLE `usos_suelo`
  ADD PRIMARY KEY (`id_uso_suelo`),
  ADD UNIQUE KEY `uq_uso_nombre` (`nombre`);

ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id_usuario`),
  ADD UNIQUE KEY `uq_usuario_correo` (`correo`),
  ADD KEY `fk_usr_rol` (`id_rol`),
  ADD KEY `fk_usr_org` (`id_organizacion`);

ALTER TABLE `arboles`
  MODIFY `id_arbol` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE `campanas`
  MODIFY `id_campana` smallint UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `clima_sitio`
  MODIFY `id_clima` int UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `especies`
  MODIFY `id_especie` smallint UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `estados_salud`
  MODIFY `id_estado` tinyint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

ALTER TABLE `familias_botanicas`
  MODIFY `id_familia` smallint UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `fotos_revision`
  MODIFY `id_foto` int UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `municipios`
  MODIFY `id_municipio` smallint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE `organizaciones`
  MODIFY `id_organizacion` smallint UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `regiones_ecologicas`
  MODIFY `id_region` tinyint UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `revisiones`
  MODIFY `id_revision` int UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `roles`
  MODIFY `id_rol` tinyint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE `sitios`
  MODIFY `id_sitio` smallint UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `tipos_organizacion`
  MODIFY `id_tipo_organizacion` tinyint UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `tipos_suelo`
  MODIFY `id_tipo_suelo` tinyint UNSIGNED NOT NULL AUTO_INCREMENT;

ALTER TABLE `usos_suelo`
  MODIFY `id_uso_suelo` tinyint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

ALTER TABLE `usuarios`
  MODIFY `id_usuario` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

DROP TABLE IF EXISTS `v_arboles_detalle`;

CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_arboles_detalle`  AS SELECT `a`.`id_arbol` AS `id_arbol`, `a`.`codigo` AS `codigo`, `e`.`nombre_comun` AS `nombre_comun`, `e`.`nombre_cientifico` AS `nombre_cientifico`, `m`.`nombre` AS `municipio`, `c`.`nombre` AS `campana`, `es`.`nombre` AS `estado`, `es`.`esta_vivo` AS `esta_vivo`, `a`.`fecha_plantacion` AS `fecha_plantacion` FROM ((((`arboles` `a` join `especies` `e` on((`e`.`id_especie` = `a`.`id_especie`))) join `municipios` `m` on((`m`.`id_municipio` = `a`.`id_municipio`))) join `estados_salud` `es` on((`es`.`id_estado` = `a`.`id_estado_actual`))) left join `campanas` `c` on((`c`.`id_campana` = `a`.`id_campana`))) ;

DROP TABLE IF EXISTS `v_supervivencia_especie`;

CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `v_supervivencia_especie`  AS SELECT `e`.`id_especie` AS `id_especie`, `e`.`nombre_comun` AS `nombre_comun`, count(`a`.`id_arbol`) AS `plantados`, coalesce(sum(`es`.`esta_vivo`),0) AS `vivos`, round(((100 * sum(`es`.`esta_vivo`)) / nullif(count(`a`.`id_arbol`),0)),1) AS `supervivencia_pct` FROM ((`especies` `e` left join `arboles` `a` on((`a`.`id_especie` = `e`.`id_especie`))) left join `estados_salud` `es` on((`es`.`id_estado` = `a`.`id_estado_actual`))) GROUP BY `e`.`id_especie`, `e`.`nombre_comun` ;

ALTER TABLE `arboles`
  ADD CONSTRAINT `fk_arb_campana` FOREIGN KEY (`id_campana`) REFERENCES `campanas` (`id_campana`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_arb_especie` FOREIGN KEY (`id_especie`) REFERENCES `especies` (`id_especie`),
  ADD CONSTRAINT `fk_arb_estado` FOREIGN KEY (`id_estado_actual`) REFERENCES `estados_salud` (`id_estado`),
  ADD CONSTRAINT `fk_arb_mun` FOREIGN KEY (`id_municipio`) REFERENCES `municipios` (`id_municipio`);

ALTER TABLE `campanas`
  ADD CONSTRAINT `fk_camp_org` FOREIGN KEY (`id_organizacion`) REFERENCES `organizaciones` (`id_organizacion`),
  ADD CONSTRAINT `fk_camp_resp` FOREIGN KEY (`id_responsable`) REFERENCES `usuarios` (`id_usuario`),
  ADD CONSTRAINT `fk_camp_sitio` FOREIGN KEY (`id_sitio`) REFERENCES `sitios` (`id_sitio`);

ALTER TABLE `clima_sitio`
  ADD CONSTRAINT `fk_clima_sitio` FOREIGN KEY (`id_sitio`) REFERENCES `sitios` (`id_sitio`) ON DELETE CASCADE;

ALTER TABLE `especies`
  ADD CONSTRAINT `fk_esp_familia` FOREIGN KEY (`id_familia`) REFERENCES `familias_botanicas` (`id_familia`);

ALTER TABLE `especies_municipio`
  ADD CONSTRAINT `fk_em_especie` FOREIGN KEY (`id_especie`) REFERENCES `especies` (`id_especie`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_em_municipio` FOREIGN KEY (`id_municipio`) REFERENCES `municipios` (`id_municipio`) ON DELETE CASCADE;

ALTER TABLE `especies_suelo`
  ADD CONSTRAINT `fk_es_especie` FOREIGN KEY (`id_especie`) REFERENCES `especies` (`id_especie`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_es_suelo` FOREIGN KEY (`id_tipo_suelo`) REFERENCES `tipos_suelo` (`id_tipo_suelo`) ON DELETE CASCADE;

ALTER TABLE `fotos_revision`
  ADD CONSTRAINT `fk_foto_revision` FOREIGN KEY (`id_revision`) REFERENCES `revisiones` (`id_revision`) ON DELETE CASCADE;

ALTER TABLE `municipios`
  ADD CONSTRAINT `fk_mun_region` FOREIGN KEY (`id_region`) REFERENCES `regiones_ecologicas` (`id_region`);

ALTER TABLE `organizaciones`
  ADD CONSTRAINT `fk_org_municipio` FOREIGN KEY (`id_municipio`) REFERENCES `municipios` (`id_municipio`),
  ADD CONSTRAINT `fk_org_tipo` FOREIGN KEY (`id_tipo_organizacion`) REFERENCES `tipos_organizacion` (`id_tipo_organizacion`);

ALTER TABLE `participantes_campana`
  ADD CONSTRAINT `fk_pc_campana` FOREIGN KEY (`id_campana`) REFERENCES `campanas` (`id_campana`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_pc_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE;

ALTER TABLE `revisiones`
  ADD CONSTRAINT `fk_rev_arbol` FOREIGN KEY (`id_arbol`) REFERENCES `arboles` (`id_arbol`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_rev_estado` FOREIGN KEY (`id_estado`) REFERENCES `estados_salud` (`id_estado`),
  ADD CONSTRAINT `fk_rev_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`);

ALTER TABLE `sitios`
  ADD CONSTRAINT `fk_sitio_mun` FOREIGN KEY (`id_municipio`) REFERENCES `municipios` (`id_municipio`),
  ADD CONSTRAINT `fk_sitio_suelo` FOREIGN KEY (`id_tipo_suelo`) REFERENCES `tipos_suelo` (`id_tipo_suelo`),
  ADD CONSTRAINT `fk_sitio_uso` FOREIGN KEY (`id_uso_suelo`) REFERENCES `usos_suelo` (`id_uso_suelo`);

ALTER TABLE `usuarios`
  ADD CONSTRAINT `fk_usr_org` FOREIGN KEY (`id_organizacion`) REFERENCES `organizaciones` (`id_organizacion`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_usr_rol` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id_rol`);
