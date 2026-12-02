-- ============================================================
-- ArboRed - Datos reales (import-04)
-- Llenado de tablas vacías o con NULLs con datos REALES
-- consultados el 1 de diciembre de 2026. Nada inventado.
-- Fuentes y pendientes: ver fuentes-datos-reales.md
-- Orden: primero catálogos, luego las tablas que los referencian.
-- Ejecutar DESPUÉS de import-01, import-02 e import-03.
-- Sin USE y sin DELIMITER (listo para la consola de Railway).
-- ============================================================
SET NAMES utf8mb4;

-- --------------------------------------------------------
-- 1) familias_botanicas (8 familias para las 10 especies)
-- Fuentes: SNIB-CONABIO, Enciclovida-CONABIO, ITTO, ECHO.
-- --------------------------------------------------------
INSERT INTO familias_botanicas (id_familia, nombre) VALUES
(1, 'Moraceae'),
(2, 'Bignoniaceae'),
(3, 'Oleaceae'),
(4, 'Cupressaceae'),
(5, 'Nyctaginaceae'),
(6, 'Fabaceae'),
(7, 'Myrtaceae'),
(8, 'Casuarinaceae');

-- --------------------------------------------------------
-- 2) regiones_ecologicas (ecorregiones WWF)
-- La ciudad de Querétaro se encuentra dentro de Bajío dry forests
-- (fuente WWF); Central Mexican matorral es la transición al norte.
-- No existe asignación oficial CONABIO por municipio (ver notas).
-- --------------------------------------------------------
INSERT INTO regiones_ecologicas (id_region, nombre, descripcion) VALUES
(1, 'Bajío dry forests', 'Bosque tropical seco del suroeste del Altiplano Mexicano, cuenca del Lerma; la ciudad de Querétaro se encuentra dentro de esta ecorregión (WWF).'),
(2, 'Central Mexican matorral', 'Matorral xerófilo del sur del Altiplano Mexicano; ecorregión de transición al norte de la ciudad de Querétaro (WWF).');

-- --------------------------------------------------------
-- 3) tipos_suelo (INEGI, Compendio municipal 2010, Edafología)
-- Vertisol 55.49%, Phaeozem 19.23%, Leptosol 6.36% del municipio.
-- Luvisol NO está en el municipio (no se incluye).
-- retencion_agua solo para Vertisol (fuente SciELO: alta retención);
-- Phaeozem y Leptosol quedan en NULL (sin fuente explícita).
-- --------------------------------------------------------
INSERT INTO tipos_suelo (id_tipo_suelo, nombre, descripcion, retencion_agua) VALUES
(1, 'Vertisol', 'Suelos muy arcillosos (>30% de arcilla), fértiles, con grietas de expansión-contracción; drenaje deficiente.', 'alta'),
(2, 'Phaeozem', 'Suelos de clima semiseco y subhúmedo, color pardo a negro, fértiles en magnesio y potasio, sin carbonatos en el subsuelo.', NULL),
(3, 'Leptosol', 'Suelos someros de menos de 25 cm de espesor o con más de 80% de piedras o gravas; limitan el desarrollo radicular y son muy susceptibles a la erosión.', NULL);

-- --------------------------------------------------------
-- 4) municipios: clave INEGI 014 (geoestadística 22014) y región 1
-- Fuente: INEGI, Compendio de información geográfica municipal 2010.
-- --------------------------------------------------------
UPDATE municipios SET clave_inegi = '014', id_region = 1 WHERE id_municipio = 1;

-- --------------------------------------------------------
-- 5) especies (UPDATE por id; no se tocan nombre_comun ni ids)
-- Rangos de altitud/precipitación y crecimiento según fichas
-- SNIB-CONABIO, Enciclovida, CONAFOR/SIRE, USDA, ECHO y otras
-- (detalle por especie en fuentes-datos-reales.md).
-- co2_kg_anual queda en NULL en las 10: ninguna fuente da
-- kg de CO2 por árbol y por año.
-- NOTA id 5: nombre aceptado Kew POWO = Hesperocyparis lusitanica;
-- CONAFOR usa el sinónimo Cupressus lusitanica.
-- NOTA id 1: altitud 400-800 m es el rango NATURAL; en Querétaro
-- (~1820 m) el ficus crece cultivado fuera de ese rango.
-- --------------------------------------------------------
UPDATE especies SET id_familia = 1, nombre_cientifico = 'Ficus benjamina', altitud_min_m = 400, altitud_max_m = 800, precipitacion_min_mm = NULL, precipitacion_max_mm = NULL, tasa_crecimiento = 'rapida', co2_kg_anual = NULL WHERE id_especie = 1;
UPDATE especies SET id_familia = 2, nombre_cientifico = 'Jacaranda mimosifolia', altitud_min_m = 500, altitud_max_m = 2400, precipitacion_min_mm = 900, precipitacion_max_mm = 1300, tasa_crecimiento = 'media', co2_kg_anual = NULL WHERE id_especie = 2;
UPDATE especies SET id_familia = 3, nombre_cientifico = 'Fraxinus uhdei', altitud_min_m = 1100, altitud_max_m = 2600, precipitacion_min_mm = 800, precipitacion_max_mm = 3000, tasa_crecimiento = 'rapida', co2_kg_anual = NULL WHERE id_especie = 3;
UPDATE especies SET id_familia = 1, nombre_cientifico = 'Ficus microcarpa', altitud_min_m = 0, altitud_max_m = 1200, precipitacion_min_mm = 500, precipitacion_max_mm = 550, tasa_crecimiento = 'rapida', co2_kg_anual = NULL WHERE id_especie = 4;
UPDATE especies SET id_familia = 4, nombre_cientifico = 'Hesperocyparis lusitanica', altitud_min_m = 1300, altitud_max_m = 3000, precipitacion_min_mm = 1000, precipitacion_max_mm = 3000, tasa_crecimiento = 'rapida', co2_kg_anual = NULL WHERE id_especie = 5;
UPDATE especies SET id_familia = 5, nombre_cientifico = 'Bougainvillea glabra', altitud_min_m = NULL, altitud_max_m = NULL, precipitacion_min_mm = NULL, precipitacion_max_mm = NULL, tasa_crecimiento = 'media', co2_kg_anual = NULL WHERE id_especie = 6;
UPDATE especies SET id_familia = 6, nombre_cientifico = 'Delonix regia', altitud_min_m = 0, altitud_max_m = 1500, precipitacion_min_mm = 750, precipitacion_max_mm = 3000, tasa_crecimiento = 'rapida', co2_kg_anual = NULL WHERE id_especie = 7;
UPDATE especies SET id_familia = 3, nombre_cientifico = 'Ligustrum lucidum', altitud_min_m = 1001, altitud_max_m = 2000, precipitacion_min_mm = NULL, precipitacion_max_mm = NULL, tasa_crecimiento = 'media', co2_kg_anual = NULL WHERE id_especie = 8;
UPDATE especies SET id_familia = 7, nombre_cientifico = 'Eucalyptus camaldulensis', altitud_min_m = 0, altitud_max_m = 600, precipitacion_min_mm = 250, precipitacion_max_mm = 635, tasa_crecimiento = 'rapida', co2_kg_anual = NULL WHERE id_especie = 9;
UPDATE especies SET id_familia = 8, nombre_cientifico = 'Casuarina equisetifolia', altitud_min_m = 0, altitud_max_m = 1750, precipitacion_min_mm = 700, precipitacion_max_mm = 2500, tasa_crecimiento = 'rapida', co2_kg_anual = NULL WHERE id_especie = 10;

-- --------------------------------------------------------
-- 6) sitios: latitud, longitud y altitud del punto representativo
-- Lat/lon: centroides OSM (Nominatim) y Wikipedia (parques nacionales).
-- Altitud: OpenTopoData SRTM 90 m en el punto (no la cumbre máxima).
-- id_tipo_suelo e id_uso_suelo quedan en NULL: no hay fuente que
-- asigne un tipo de suelo o uso de suelo a cada sitio puntual.
-- --------------------------------------------------------
UPDATE sitios SET latitud = 20.621376, longitud = -100.397895, altitud_m = 1826 WHERE id_sitio = 1;
UPDATE sitios SET latitud = 20.691890, longitud = -100.456606, altitud_m = 1862 WHERE id_sitio = 2;
UPDATE sitios SET latitud = 20.593400, longitud = -100.410000, altitud_m = 1834 WHERE id_sitio = 3;
UPDATE sitios SET latitud = 20.838495, longitud = -100.371493, altitud_m = 2759 WHERE id_sitio = 4;
UPDATE sitios SET latitud = 20.531155, longitud = -100.359340, altitud_m = 2323 WHERE id_sitio = 5;
UPDATE sitios SET latitud = 20.555201, longitud = -100.341079, altitud_m = 2138 WHERE id_sitio = 6;
UPDATE sitios SET latitud = 20.669493, longitud = -100.458033, altitud_m = 1832 WHERE id_sitio = 7;
UPDATE sitios SET latitud = 20.752548, longitud = -100.423229, altitud_m = 2153 WHERE id_sitio = 8;
UPDATE sitios SET latitud = 20.886958, longitud = -100.451031, altitud_m = 2241 WHERE id_sitio = 9;
UPDATE sitios SET latitud = 20.730017, longitud = -100.500815, altitud_m = 2072 WHERE id_sitio = 10;

-- --------------------------------------------------------
-- 7) clima_sitio: WorldClim 2.1, resolución 10 minutos,
-- periodo base 1970-2000. bio1 = temp. media anual (°C),
-- bio12 = precipitación anual (mm), muestreados del raster
-- wc2.1_10m_bio.zip (geodata.ucdavis.edu).
-- anio = 1985: punto medio del periodo 1970-2000, usado como año
-- representativo de la normal climatológica (no es un año observado).
-- A 10' (~18.5 km por celda) solo hay 4 combinaciones distintas
-- para los 10 sitios; los valores repetidos son correctos.
-- --------------------------------------------------------
INSERT INTO clima_sitio (id_clima, id_sitio, anio, temp_media_c, precipitacion_anual_mm, fuente) VALUES
(1, 1, 1985, 18.0, 593, 'WorldClim 2.1 (1970-2000)'),
(2, 2, 1985, 17.2, 527, 'WorldClim 2.1 (1970-2000)'),
(3, 3, 1985, 18.0, 593, 'WorldClim 2.1 (1970-2000)'),
(4, 4, 1985, 16.2, 528, 'WorldClim 2.1 (1970-2000)'),
(5, 5, 1985, 18.0, 593, 'WorldClim 2.1 (1970-2000)'),
(6, 6, 1985, 18.0, 593, 'WorldClim 2.1 (1970-2000)'),
(7, 7, 1985, 17.2, 527, 'WorldClim 2.1 (1970-2000)'),
(8, 8, 1985, 17.2, 527, 'WorldClim 2.1 (1970-2000)'),
(9, 9, 1985, 16.2, 528, 'WorldClim 2.1 (1970-2000)'),
(10, 10, 1985, 16.6, 586, 'WorldClim 2.1 (1970-2000)');

-- --------------------------------------------------------
-- 8) especies_municipio: solo las 9 especies con presencia
-- confirmada en el municipio de Querétaro (API iNaturalist,
-- bbox municipal 20.50-20.93 N, -100.60--100.28 O, 1 dic 2026).
-- EXCLUIDA: Bougainvillea glabra (id 6), 0 observaciones.
-- Muchas observaciones son de árboles plantados (presencia urbana,
-- no población silvestre).
-- --------------------------------------------------------
INSERT INTO especies_municipio (id_especie, id_municipio, id_especie_municipio) VALUES
(1, 1, 1),
(2, 1, 2),
(3, 1, 3),
(4, 1, 4),
(5, 1, 5),
(7, 1, 6),
(8, 1, 7),
(9, 1, 8),
(10, 1, 9);

-- --------------------------------------------------------
-- 9) especies_suelo: SIN FILAS.
-- Ninguna fuente oficial vincula estas especies a Vertisol,
-- Phaeozem o Leptosol por nombre; solo describen cualidades
-- ("bien drenado", "arcilloso"), que no equivalen a un tipo.
-- --------------------------------------------------------
