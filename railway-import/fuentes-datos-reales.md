# ArboRed — Fuentes de los datos reales (import-04)

Fecha de consulta de todas las fuentes: **1 de diciembre de 2026**.
Regla aplicada: ningún valor fue inventado ni aproximado a ojo. Cuando no se
encontró el dato en una fuente consultada, el campo quedó en `NULL` y se
anota abajo el motivo. Los valores ya llenos en la base (superficies y
descripciones de sitios, usos_suelo, usuarios, estados_salud, roles) no se
tocaron.

---

## 1. Especies (10 UPDATE) y familias_botanicas (8 INSERT)

| id | Especie (nombre científico) | Familia | Fuente principal (URL exacta) |
|---|---|---|---|
| 1 | *Ficus benjamina* | Moraceae (1) | SNIB-CONABIO, ejemplar: https://www.snib.mx/snibgeoportal/Ejemplar.php?id=702799d3e5f97b1635dccfc13c35cb31 · Altitud 400–800 m: https://www.lifeder.com/ficus-benjamina/ · Crecimiento rápido: https://investigacionagrariaap.com/ficha-tecnica-ficus-o-laurel-de-la-india-ficus-benjamina-l/?print=print |
| 2 | *Jacaranda mimosifolia* | Bignoniaceae (2) | Enciclovida-CONABIO: https://enciclovida.mx/especies/163241-jacarandamimosifolia · Altitud 500–2400 m y precipitación 900–1300 mm: Orwa et al. 2009, citado en https://definicion.edu.lat/academia/C00E7F92C1422DFECC7227FC1BC44D76.html · Crecimiento moderado (UNR): https://unr.edu.ar/wp-content/uploads/2026/10/Fichas-Tecnicas-entrega-anual-de-nativas-2026-2-2.pdf |
| 3 | *Fraxinus uhdei* | Oleaceae (3) | Ficha técnica: https://ruffordorg.s3.amazonaws.com/media/project_reports/Ficha%20T%C3%A9cnica%20Fraxinus%20uhdei.pdf · Altitud 1100–2600 m y crecimiento rápido: ficha CONABIO http://es.scribd.com/document/324649214/53-oleac1m-fresno-pdf · Precipitación 800–3000 mm: J. K. Francis, USDA, https://docslib.org/download/2055504/fraxinus-uhdei-28 |
| 4 | *Ficus microcarpa* | Moraceae (1) | ITESO: https://iteso.mx/web/general/detalle?group_id=13139819 · Altitud 0–1200 m y precipitación 500–550 mm: tesis UABC https://repositorioinstitucional.uabc.mx/server/api/core/bitstreams/3baa7672-7d43-41c1-845d-028d0176f2c4/content · Crecimiento rápido: https://arbolado.cucea.udg.mx/?arbolado_nombre=31&q=arbolado/especies/mostrar/ |
| 5 | *Hesperocyparis lusitanica* (sin. *Cupressus lusitanica*) | Cupressaceae (4) | Nombre aceptado Kew POWO, vía https://en.wikipedia.org/wiki/Hesperocyparis_lusitanica · Ficha CONAFOR (usa *Cupressus lusitanica*): http://www.conafor.gob.mx:8080/documentos/docs/13/912Cupressus%20lusitanica1.pdf · Familia: https://www.tropicaltimber.info/specie/cipres-cupressus-lusitanica/?print=true |
| 6 | *Bougainvillea glabra* | Nyctaginaceae (5) | SNIB-CONABIO: http://www.snib.mx/snibgeoportal/Ejemplar.php?id=fde2483e20afbb84d0e06384644d1e1c · Crecimiento mediano: https://es.scribd.com/document/63021044/La-Santa-Rita |
| 7 | *Delonix regia* | Fabaceae (6) | SNIB-CONABIO: http://www.snib.mx/snibgeoportal/Ejemplar.php?id=f41754d8d54ecb44815380f495a09122 · Altitud, precipitación y crecimiento: ficha SIRE-CONAFOR https://es.scribd.com/document/440286414/plagas-Delonix-regia |
| 8 | *Ligustrum lucidum* | Oleaceae (3) | SNIB-CONABIO: https://www.snib.mx/snibgeoportal/Ejemplar.php?id=6e3d6668cc5d5fdaeb890806f8280f33 · Altitud 1001–2000 m y crecimiento medio: Catálogo de Flora del Valle de Aburrá (EIA) https://catalogofloravalleaburra.eia.edu.co/species/82 |
| 9 | *Eucalyptus camaldulensis* | Myrtaceae (7) | ECHO: https://api.echocommunity.org/pdf/es/8e5f30d6-97b9-4996-bd80-d7aa2c338c8d/red-gum-eucalyptus.pdf · Altitud 0–600 m y crecimiento: https://investigacionagrariaap.com/ficha-tecnica-eucalipto-eucalyptus-camaldulensis-dehnh/?print=pdf |
| 10 | *Casuarina equisetifolia* | Casuarinaceae (8) | CONABIO, Malezas de México: http://www.conabio.gob.mx/malezasdemexico/casuarinaceae/casuarina-equisetifolia/fichas/ficha.htm · Altitud, precipitación y crecimiento: Parrotta, USDA, https://rngr.net/publications/arboles-de-puerto-rico/casuarina-equisetifolia/at_download/file |

**Advertencias sobre especies (para verificar en campo antes de entregar):**
- Ids 1 y 4 podrían ser la misma especie: *Ficus benjamina* también se vende como "laurel de la India" (Manual de Arbolado de Guadalajara, https://es.scribd.com/document/424176739/Manual-arbolado-ver1-8-pdf). Confirmar que haya dos árboles distintos.
- Id 1, altitud 400–800 m es el rango **natural**; en Querétaro (~1820 m) el ficus crece cultivado fuera de ese rango. El catálogo del Valle de Aburrá lo registra cultivado de 0 a 2000 m: https://catalogofloravalleaburra.eia.edu.co/species/70
- Id 5: Kew POWO acepta hoy *Hesperocyparis lusitanica*; CONAFOR sigue usando *Cupressus lusitanica*. Se guardó el nombre POWO. Si el árbol es columnar tipo "lápiz", podría ser *Cupressus sempervirens*: verificar en campo.
- Id 6: *B. glabra* vs *B. spectabilis* no se distinguen sin ver la planta; `tasa_crecimiento = 'media'` es de **confianza baja** (documento Scribd) y otra fuente comercial dice "rápido": https://grupoelviverito.mitiendanube.com/productos/santa-rita/
- Conflictos de crecimiento anotados: Jacaranda `media` (UNR) vs "rápido" en Fundación Natura https://www.fundacionnatura.org/glosario/jacaranda/ ; Trueno `media` (catálogo EIA) vs "rápido" en https://es.wikipedia.org/wiki/Ligustrum_lucidum . Se eligió la fuente con categoría explícita.
- Rangos con fuentes que discrepan (no se promedió): Fresno 1100–2600 m (otras: 1000–2500); Ciprés 1300–3000 m (otra: 1500–3200); Tabachín máx. 1500 m (otra: 1000). Jacaranda: la fuente dice "900–1300 mm o más", así que 1300 es un mínimo del máximo.

---

## 2. Municipios y regiones_ecologicas

- **Municipio Querétaro, clave INEGI `014`** (clave geoestadística 22014 = estado 22 + municipio 014). Fuente: INEGI, *Compendio de información geográfica municipal 2010, Querétaro, Querétaro*, pág. 1: https://www.inegi.org.mx/contenidos/app/mexicocifras/datos_geograficos/22/22014.pdf
- Coordenadas del municipio (mismo compendio): 20°30′–20°56′ N, 100°17′–100°36′ O; altitud 1700–2800 m. Fisiografía: Eje Neovolcánico 89.91% / Mesa del Centro 10.09%.
- **Región 1, Bajío dry forests**: WWF Terrestrial Ecoregions; la fuente afirma literalmente que "The cities of Guadalajara, Morelia, and Querétaro lie within the ecoregion": https://en.wikipedia.org/wiki/Baj%C3%ADo_dry_forests
- **Región 2, Central Mexican matorral**: WWF; cubre el estado de Querétaro y limita al suroeste con los Bajío dry forests; transición al norte de la ciudad: https://en.wikipedia.org/wiki/List_of_ecoregions_in_Mexico y https://www.ecotenet.org/ecoregions/414
- CONABIO (https://www.biodiversidad.gob.mx/ecosistemas, consultada 1 dic 2026) es una página general sin listado municipio→ecorregión, por lo que **no hay asignación oficial CONABIO por municipio**. El municipio se asignó a la región 1 porque la ciudad está dentro de ella; el polígono exacto municipio↔ecorregión queda pendiente de verificar contra un mapa WWF/CONABIO.

---

## 3. Tipos_suelo (3 INSERT)

Fuente principal: INEGI, mismo compendio municipal, sección Edafología: Vertisol 55.49%, Phaeozem 19.23%, Leptosol 6.36% (resto: zona urbana 18.50% + agua 0.42%). URL: https://www.inegi.org.mx/contenidos/app/mexicocifras/datos_geograficos/22/22014.pdf

| Tipo | Descripción (fuente) | retencion_agua |
|---|---|---|
| Vertisol | Muy arcilloso, fértil, grietas de expansión-contracción. Retención **alta**: SciELO, "alta retención de humedad": https://www.scielo.org.mx/scielo.php?script=sci_arttext&pid=S0187-57792008000400005 | `alta` |
| Phaeozem | Descripción: INEGI, cuadro de suelos dominantes: https://www.inegi.org.mx/app/cuadroentidad/Jal/2019/01/1_8 | NULL (sin fuente explícita de retención) |
| Leptosol | Descripción: INEGI (mismo cuadro) y SEMARNAT, Atlas: http://gisviewer.semarnat.gob.mx/geointegrador/enlace/atlas2010/atlas_suelos.pdf | NULL (sin fuente explícita verificada; no se asignó `baja` sin respaldo textual) |

Luvisol **excluido**: no aparece en el municipio según INEGI (sí en municipios vecinos como Arroyo Seco).

---

## 4. Sitios (10 UPDATE: latitud, longitud, altitud_m)

Lista oficial de las 10 ANP con superficies y categorías: Municipio de Querétaro, https://municipiodequeretaro.gob.mx/wp-content/uploads/2021/11/Areas-Naturales-Protegidas-2024.pdf

| id | Punto representativo y fuente (URL exacta) | Altitud (fuente) |
|---|---|---|
| 1 Bordo Benito Juárez | Nominatim OSM, way 355226400: https://nominatim.openstreetmap.org/search?q=Bordo+Benito+Juarez%2C+Queretaro%2C+Mexico&format=jsonv2 | OpenTopoData SRTM 90 m: https://api.opentopodata.org/v1/srtm90m |
| 2 Cañada Juriquilla | Nominatim OSM, way 1251477151: https://nominatim.openstreetmap.org/search?q=Canada+Juriquilla%2C+Juriquilla%2C+Queretaro%2C+Mexico&format=jsonv2 | SRTM 90 m |
| 3 Cerro de las Campanas | Wikipedia (20°35′36″N 100°24′36″O): https://es.wikipedia.org/wiki/Cerro_de_las_Campanas | SRTM 90 m (1834 m; publicado 1835–1836 m) |
| 4 Cerro Grande | Nominatim OSM, nodo-cumbre 10210736638: https://nominatim.openstreetmap.org/search?q=Cerro+Grande%2C+Queretaro%2C+Mexico&format=jsonv2 · Cumbre 2760 m: https://peakvisor.com/peak/cerro-grande-roijf4h1.html y decreto municipal https://www.municipiodequeretaro.gob.mx/wp-content/uploads/2021/11/Decreto-Cerro-Grande-y-Sierra-del-Raspino.pdf | SRTM 90 m (2759 m) |
| 5 El Cimatario | Wikipedia (20°31′52″N 100°21′34″O): https://es.wikipedia.org/wiki/Parque_nacional_El_Cimatario · Cumbre 2350 m: https://es.wikipedia.org/wiki/Cerro_del_Cimatario | SRTM 90 m (2323 m en el punto, no la cumbre) |
| 6 El Tángano | Nominatim OSM, way 354974024: https://nominatim.openstreetmap.org/search?q=El+Tangano%2C+Queretaro%2C+Mexico&format=jsonv2 · Cerro El Tángano 2170 m: Anuario Económico Municipal 2021 https://municipiodequeretaro.gob.mx/programa-anuario-2021/pdf/AEM2021_00_ESP.pdf | SRTM 90 m (2138 m) |
| 7 Jurica Poniente | Nominatim OSM, way 1251478447: https://nominatim.openstreetmap.org/search?q=Jurica+Poniente%2C+Queretaro%2C+Mexico&format=jsonv2 | SRTM 90 m |
| 8 Montenegro | Nominatim OSM, way 1251490044: https://nominatim.openstreetmap.org/search?q=Montenegro%2C+Santa+Rosa+Jauregui%2C+Queretaro%2C+Mexico&format=jsonv2 | SRTM 90 m |
| 9 Sierra El Raspiño | Localidad El Raspiño, elevationmap.net: https://elevationmap.net/el-raspino-queretaro-mx-1005461812 (publica elev. 2260 m) · Existencia del ANP: decreto municipal (mismo PDF que Cerro Grande) | SRTM 90 m (2241 m) |
| 10 Zona Occidental de Microcuencas | Nominatim OSM, way 1251469650 (primer polígono; el ANP es multipolígono): https://nominatim.openstreetmap.org/search?q=Zona+Occidental+de+Microcuencas%2C+Queretaro%2C+Mexico&format=jsonv2 | SRTM 90 m |

**Caveats de sitios:** Sierra El Raspiño no existe como objeto en OSM/Nominatim (0 resultados); se usó la localidad El Raspiño, en el extremo norte del municipio donde el decreto ubica el ANP — el centroide exacto del polígono queda pendiente de digitalizar. Zona Occidental de Microcuencas es multipolígono (12 234 ha); se usó su primer polígono OSM. El centroide de El Tángano cae en la porción del ANP del lado de El Marqués (el ANP abarca Querétaro, El Marqués y Huimilpan). Cañada Juriquilla: la tabla municipal la ubica en Félix Osores Sotomayor y OSM en Santa Rosa Jáuregui/Juriquilla; las coordenadas no cambian. `altitud_m` es la altitud SRTM del punto representativo, no la cumbre máxima del área.

---

## 5. Clima_sitio (10 INSERT) — WorldClim 2.1

- Fuente: https://worldclim.org/data/worldclim21.html · Archivo descargado y muestreado: `wc2.1_10m_bio.zip` desde https://geodata.ucdavis.edu/climate/worldclim/2_1/base/wc2.1_10m_bio.zip (49 869 449 bytes, HTTP 200, 1 dic 2026). Variables: bio1 (temperatura media anual, °C) y bio12 (precipitación anual, mm), resolución 10 minutos, periodo base 1970–2000. Unidades verificadas con lugares conocidos (Mexicali 22.90 °C, CDMX 17.03 °C, Mérida 26.03 °C).
- **Año representativo `anio = 1985`**: punto medio del periodo 1970–2000; representa la normal climatológica de 30 años, no es un año observado.
- **Limitación real**: a 10' (~18.5 km por celda) los 10 sitios caen en solo 4 celdas distintas, por eso bio1/bio12 se repiten (18.0/593, 17.2/527, 16.2/528, 16.6/586). No es un error de muestreo; para valores diferenciados por sitio habría que usar WorldClim 2.1 a 30 segundos.
- Valores bio1 del raster con 2 decimales (redondeados a 1 decimal en la tabla decimal(4,1)): 18.00, 17.19, 18.00, 16.24, 18.00, 18.00, 17.19, 17.19, 16.24, 16.63.

---

## 6. Especies_municipio (9 INSERT)

Fuente: API pública de iNaturalist, 1 dic 2026. Patrón consultado:
`https://api.inaturalist.org/v1/observations?taxon_name=<especie>&nelat=20.93&nelng=-100.28&swlat=20.50&swlng=-100.60&per_page=1`
El bbox es el del municipio según INEGI (20°30′–20°56′ N, 100°17′–100°36′ O). También se consultó https://www.naturalista.mx/ (versión mexicana de iNaturalist).

| Especie | Observaciones en el municipio | Incluida |
|---|---|---|
| *Ficus benjamina* | 52 | Sí |
| *Jacaranda mimosifolia* | 129 | Sí |
| *Fraxinus uhdei* | 50 | Sí |
| *Ficus microcarpa* | 10 | Sí |
| *Cupressus lusitanica* (sin. de *Hesperocyparis lusitanica*) | 12 | Sí |
| *Bougainvillea glabra* | **0** | **No** |
| *Delonix regia* | 126 | Sí |
| *Ligustrum lucidum* | 10 | Sí |
| *Eucalyptus camaldulensis* | 11 | Sí |
| *Casuarina equisetifolia* | 16 | Sí |

*Bougainvillea glabra* quedó fuera: 0 observaciones en el municipio (el género suma 414 en la zona metropolitana, probablemente como *B. spectabilis*, 3 obs.). Advertencia: muchas observaciones son de árboles plantados; el conteo confirma presencia urbana, no población silvestre.

---

## 7. Especies_suelo — sin filas

Ninguna fuente consultada (CONABIO, CONAFOR, Enciclovida) asigna a estas especies un tipo de suelo WRB/INEGI por nombre (Vertisol, Phaeozem o Leptosol). Las fuentes solo describen cualidades ("profundo, bien drenado, arcilloso"), que no equivalen a un tipo de suelo. Notas cualitativas encontradas (no usadas como FK):
- *Fraxinus uhdei* (CONABIO): "suelos arcillosos, arenosos… profundos, fértiles, frescos y húmedos"; "demandante de suelos con buen drenaje": http://www.conabio.gob.mx/conocimiento/info_especies/arboles/doctos/53-oleac1m.pdf y https://enciclovida.mx/especies/166101-fraxinus-uhdei
- *Jacaranda mimosifolia*: "prefiere suelo bien drenado" solo en fuentes comerciales/divulgativas, no oficiales.

---

## 8. Lo que NO se pudo llenar y por qué

| Campo / tabla | Estado | Motivo |
|---|---|---|
| `especies.co2_kg_anual` (las 10) | NULL | Ninguna fuente da kg de CO₂ por árbol y por año. Se descartó el dato viral "27 toneladas/año por jacaranda" (sin fuente primaria, implausible). Existe un estudio SciELO (Ibagué, 2021) con tasas de **carbono** (no CO₂): *F. benjamina* 56,5 kg C/árbol/año y *E. camaldulensis* 42,9 kg C/árbol/año — https://www.scielo.br/j/asoc/a/wbKJqNxLcPPnkcxTTtr5Rfz/?format=pdf&lang=es&ilang=pt_BR — que convertidos (×44/12) serían ≈207,2 y ≈157,3 kg CO₂/año, pero no se cargaron porque la regla era usar solo cifras de CO₂ dadas por la fuente. Si la maestra acepta la conversión con su factor, esos dos valores pueden cargarse citando el estudio + factor 44/12. |
| `especies.precipitacion_min/max_mm` (ids 1, 6, 8) | NULL | Ninguna fuente consultada da un rango anual en mm para *F. benjamina*, *B. glabra* ni *L. lucidum*. |
| `especies.altitud_min/max_m` (id 6) | NULL | Ninguna fuente da un rango altitudinal para *B. glabra*; solo registros puntuales SNIB (1025 m en Morelos; 2241 m en Texcoco), que no forman un rango. |
| `especies.tasa_crecimiento` (id 6) | `media` de confianza baja | Fuente: documento Scribd; otra fuente comercial dice "rápido". Si la maestra exige fuente CONABIO/CONAFOR, dejarla en NULL. |
| `tipos_suelo.retencion_agua` (Phaeozem, Leptosol) | NULL | Sin fuente explícita de retención; no se quiso inferir. |
| `sitios.id_tipo_suelo`, `sitios.id_uso_suelo` (los 10) | NULL | No hay fuente que asigne un tipo de suelo o uso de suelo a cada sitio puntual (solo porcentajes municipales de INEGI). |
| `especies_suelo` (tabla completa) | Sin filas | Ninguna fuente vincula estas especies a Vertisol/Phaeozem/Leptosol por nombre (ver §7). |
| `especies_municipio` id 6 (*B. glabra*) | Sin fila | 0 observaciones iNaturalist en el municipio (ver §6). |
| `municipios.id_region` | 1 (Bajío dry forests) | Asignación WWF verificada para la ciudad; el polígono exacto municipio↔ecorregión no está verificado contra mapa CONABIO/WWF (CONABIO no publica lista por municipio). |
| `clima_sitio` por sitio | Valores repetidos en 4 celdas | Limitación de la resolución 10' de WorldClim 2.1 (ver §5). |
| `sitios` Sierra El Raspiño (id 9) | Punto = localidad El Raspiño | Sin objeto OSM ni centroide oficial publicado; centroide exacto del polígono pendiente de digitalizar. |

---

## 9. Otras fuentes consultadas (pedidas por la usuaria)

- Naturalista / iNaturalistMX: https://www.naturalista.mx/ y https://www.inaturalist.org/pages/datos
- Enciclovida (CONABIO): https://enciclovida.mx
- SNIB (CONABIO): https://www.snib.mx
- WorldClim 2.1: https://worldclim.org/data/worldclim21.html
- INEGI, uso de suelo y vegetación: https://www.inegi.org.mx/temas/usosuelo/
- CONAFOR: https://www.gob.mx/conafor
- SEMARNAT, compendio de reforestación: https://apps1.semarnat.gob.mx:8443/dgeia/compendio_2018/archivos/01_rforestales/D3_RFORESTA09_05.pdf
- Datos abiertos: http://datos.gob.mx/
