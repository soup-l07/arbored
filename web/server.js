const fs = require('fs'), path = require('path'), express = require('express'), mysql = require('mysql2/promise'), bcrypt = require('bcryptjs'), crypto = require('crypto');
const app = express(); app.use(express.json({ limit: '8mb' }));
const SECRET = process.env.SESSION_SECRET || crypto.randomBytes(32).toString('hex');
const pool = mysql.createPool({ host: process.env.DB_HOST || 'db', port: process.env.DB_PORT || 3306, user: process.env.DB_USER,
  password: process.env.DB_PASSWORD, database: process.env.DB_NAME || 'arbored_db', charset: 'utf8mb4', dateStrings: true, connectionLimit: 5 });
const q = async (sql, p = []) => (await pool.query(sql, p))[0];

// Sesión: token firmado (HMAC) en cookie httpOnly
const firma = b => crypto.createHmac('sha256', SECRET).update(b).digest('base64url');
const crear = p => { const b = Buffer.from(JSON.stringify(p)).toString('base64url'); return b + '.' + firma(b); };
const leer = t => { try { const [b, s] = (t || '').split('.'); const e = firma(b); if (!s || s.length !== e.length || !crypto.timingSafeEqual(Buffer.from(s), Buffer.from(e))) return null;
  const p = JSON.parse(Buffer.from(b, 'base64url')); return p.exp > Date.now() ? p : null; } catch { return null; } };
const cookie = req => (req.headers.cookie || '').split(';').map(c => c.trim().split('=')).find(c => c[0] === 'arbored')?.[1];
const intentos = new Map();

const bad = m => Object.assign(new Error(m), { cliente: true });
const ok = fn => (req, res) => fn(req, res).catch(e => {
  if (e.cliente) return res.status(400).json({ error: e.message });
  const cli = ['ER_DUP_ENTRY', 'ER_NO_REFERENCED_ROW_2', 'ER_BAD_NULL_ERROR', 'ER_TRUNCATED_WRONG_VALUE', 'ER_WARN_DATA_OUT_OF_RANGE', 'ER_ROW_IS_REFERENCED_2', 'ER_DATA_TOO_LONG'].includes(e.code);
  res.status(cli ? 400 : 500).json({ error: e.code === 'ER_ROW_IS_REFERENCED_2' ? 'No se puede eliminar: tiene registros relacionados.' : e.code === 'ER_DUP_ENTRY' ? 'Ya existe un registro con ese dato (código, correo o nombre).' : cli ? 'Revisa los datos enviados.' : 'Error del servidor' }); if (!cli) console.error(e); });

app.post('/api/login', ok(async (req, res) => {
  const ip = req.ip, r = intentos.get(ip) || { n: 0, t: Date.now() };
  if (Date.now() - r.t > 60000) { r.n = 0; r.t = Date.now(); }
  if (r.n >= 8) return res.status(429).json({ error: 'Demasiados intentos. Espera un minuto.' });
  const { correo = '', password = '' } = req.body;
  const [u] = await q(`SELECT u.id_usuario, u.nombre, u.apellidos, u.password_hash, u.id_organizacion, o.nombre org_nombre FROM usuarios u LEFT JOIN organizaciones o ON o.id_organizacion=u.id_organizacion WHERE u.correo=? AND u.activo=1`, [String(correo).trim().toLowerCase()]);
  if (!u || !(await bcrypt.compare(String(password), u.password_hash))) { r.n++; intentos.set(ip, r); return res.status(401).json({ error: 'Correo o contraseña incorrectos.' }); }
  intentos.delete(ip);
  const nombre = `${u.nombre} ${u.apellidos}`, org = u.id_organizacion ?? null, orgNombre = u.org_nombre || null;
  res.setHeader('Set-Cookie', `arbored=${crear({ id: u.id_usuario, nombre, org, orgNombre, exp: Date.now() + 8 * 3600e3 })}; HttpOnly; SameSite=Strict; Path=/; Max-Age=28800`);
  res.json({ nombre, org, orgNombre });
}));
app.post('/api/logout', (req, res) => { res.setHeader('Set-Cookie', 'arbored=; HttpOnly; SameSite=Strict; Path=/; Max-Age=0'); res.json({ ok: true }); });
app.get('/api/sesion', (req, res) => { const s = leer(cookie(req)); s ? res.json({ nombre: s.nombre, org: s.org ?? null, orgNombre: s.orgNombre || null }) : res.status(401).json({ error: 'Sin sesión' }); });
app.use('/api', (req, res, next) => { const s = leer(cookie(req)); if (!s) return res.status(401).json({ error: 'Inicia sesión' }); req.user = s; next(); });

// Alcance de campaña: el usuario con id_organizacion es un aliado y solo ve los
// datos de su organización; id_organizacion NULL = administrador del equipo, ve todo.
const soloAdmin = (req, res, next) => req.user.org ? res.status(403).json({ error: 'Solo el equipo administrador puede hacer esto.' }) : next();
// Fragmento SQL para limitar ejemplares a la campaña del usuario (alias de arboles)
const scArbol = (req, alias = 'a') => req.user.org ? ` AND ${alias}.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=${Number(req.user.org)})` : '';


const UP = path.join(__dirname, 'uploads'); fs.mkdirSync(UP, { recursive: true });
const guardarFoto = d => { if (!d) return null; const m = /^data:image\/jpeg;base64,([A-Za-z0-9+/=]+)$/.exec(d); if (!m) throw bad('La foto debe ser JPG.');
  const b = Buffer.from(m[1], 'base64'); if (b.length > 3e6 || b[0] !== 0xFF || b[1] !== 0xD8) throw bad('Foto inválida o mayor a 3 MB.');
  const n = crypto.randomUUID() + '.jpg'; fs.writeFileSync(path.join(UP, n), b); return '/uploads/' + n; };
app.use('/uploads', (req, res, next) => leer(cookie(req)) ? next() : res.status(401).end(), express.static(UP));
const ESTADO = n => `(SELECT id_estado FROM estados_salud WHERE nombre='${n}')`;
const nz = v => (v === '' || v === undefined ? null : v);

// Código automático de ejemplar: {id_especie}{consecutivo de 2 dígitos}-{iniciales del municipio}
// El número de especie es su id en la base (1 Ficus, 2 Jacaranda, 3 Fresno, 4 Laurel de la India,
// 5 Ciprés, 6 Bugambilia, 7 Tabachín, 8 Trueno, 9 Eucalipto, 10 Casuarina). El consecutivo es
// (ejemplares ya registrados de esa especie, incluyendo los dados de baja) + 1. Las iniciales del
// municipio son la primera letra de cada palabra en mayúsculas (Querétaro → Q, El Marqués → EM).
// Ejemplos: primer Ficus en Querétaro → 101-Q; primera Bugambilia en Querétaro → 601-Q;
// segunda Bugambilia en El Marqués → 602-EM. Si el consecutivo pasa de 99 usa 3 dígitos.
const iniciales = nombre => String(nombre || '').split(/[\s\-]+/).filter(Boolean).map(p => p[0].toUpperCase()).join('') || 'X';
const codigoPara = async (cn, id_especie, id_municipio) => {
  const [[mu]] = await cn.query('SELECT nombre FROM municipios WHERE id_municipio=?', [id_municipio]);
  if (!mu) throw bad('El municipio no existe.');
  const [[c]] = await cn.query('SELECT COUNT(*) n FROM arboles WHERE id_especie=?', [id_especie]);
  return `${id_especie}${String(c.n + 1).padStart(2, '0')}-${iniciales(mu.nombre)}`;
};

app.get('/api/resumen', ok(async (req, res) => {
  const org = req.user.org ? Number(req.user.org) : null;
  const S = org ? `a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=${org})` : '1=1';
  const [t] = await q(`SELECT COUNT(*) total, COALESCE(SUM(es.esta_vivo),0) vivos, COALESCE(SUM(es.nombre='Enfermo'),0) enfermos, COALESCE(SUM(es.nombre='Muerto'),0) muertos FROM arboles a JOIN estados_salud es ON es.id_estado=a.id_estado_actual WHERE a.activo=1 AND ${S}`);
  const [e] = await q(`SELECT COUNT(*) n FROM entregas en JOIN arboles a ON a.id_arbol=en.id_arbol WHERE ${S}`);
  const [c] = await q(`SELECT COUNT(DISTINCT c.id_ciudadano) n FROM ciudadanos c JOIN entregas en ON en.id_ciudadano=c.id_ciudadano JOIN arboles a ON a.id_arbol=en.id_arbol WHERE c.activo=1 AND ${S}`);
  const [s] = await q('SELECT COUNT(*) n, COALESCE(SUM(superficie_ha),0) ha FROM sitios WHERE activo=1');
  const [d] = await q(`SELECT ROUND(AVG(x.d)) dias FROM (SELECT DATEDIFF(MIN(r.fecha_revision), en.fecha_entrega) d FROM entregas en JOIN arboles a ON a.id_arbol=en.id_arbol JOIN revisiones r ON r.id_arbol=en.id_arbol AND r.id_estado=${ESTADO('Muerto')} WHERE ${S} GROUP BY en.id_entrega) x`);
  res.json({ total: t.total, vivos: Number(t.vivos), enfermos: Number(t.enfermos), muertos: Number(t.muertos), entregas: e.n, ciudadanos: c.n, sitios: s.n, hectareas: Number(s.ha), dias_muerte: d.dias,
    municipios: await q(`SELECT m.nombre, COUNT(*) n FROM arboles a JOIN municipios m ON m.id_municipio=a.id_municipio WHERE a.activo=1 AND ${S} GROUP BY m.nombre ORDER BY n DESC`),
    tipos: await q(`SELECT COALESCE(e.tipo_planta,'sin clasificar') tipo, COUNT(*) n FROM arboles a JOIN especies e ON e.id_especie=a.id_especie WHERE a.activo=1 AND ${S} GROUP BY tipo ORDER BY n DESC`),
    especies: org ? await q(`SELECT e.id_especie, e.nombre_comun, COUNT(a.id_arbol) plantados, COALESCE(SUM(es.esta_vivo),0) vivos, ROUND(((100*SUM(es.esta_vivo))/NULLIF(COUNT(a.id_arbol),0)),1) supervivencia_pct FROM especies e LEFT JOIN arboles a ON a.id_especie=e.id_especie AND a.activo=1 AND a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=${org}) LEFT JOIN estados_salud es ON es.id_estado=a.id_estado_actual GROUP BY e.id_especie, e.nombre_comun HAVING plantados>0 ORDER BY supervivencia_pct DESC, plantados DESC`)
      : await q('SELECT * FROM v_supervivencia_especie WHERE plantados>0 ORDER BY supervivencia_pct DESC, plantados DESC'),
    areas: await q('SELECT nombre, superficie_ha FROM sitios WHERE activo=1 ORDER BY superficie_ha DESC') });
}));
// Catálogos para los formularios (con el alcance de campaña donde aplica)
app.get('/api/catalogos', ok(async (req, res) => { const org = req.user.org ? Number(req.user.org) : null;
  const ciudadanos = org
    ? await q(`SELECT id_ciudadano, CONCAT(nombre,' ',apellidos) AS nombre, correo FROM ciudadanos c WHERE c.activo=1 AND EXISTS (SELECT 1 FROM entregas en JOIN arboles a ON a.id_arbol=en.id_arbol WHERE en.id_ciudadano=c.id_ciudadano AND a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=${org})) ORDER BY nombre, apellidos`)
    : await q("SELECT id_ciudadano, CONCAT(nombre,' ',apellidos) AS nombre, correo FROM ciudadanos WHERE activo=1 ORDER BY nombre, apellidos");
  res.json({
    especies: await q('SELECT id_especie, nombre_comun, tipo_planta FROM especies WHERE activo=1 ORDER BY nombre_comun'),
    municipios: await q('SELECT id_municipio, nombre FROM municipios ORDER BY nombre'),
    estados: await q('SELECT id_estado, nombre FROM estados_salud'),
    campanas: await q(`SELECT id_campana, nombre FROM campanas WHERE activo=1${org ? ` AND id_organizacion=${org}` : ''} ORDER BY nombre`),
    tipos_organizacion: await q('SELECT id_tipo_organizacion, nombre FROM tipos_organizacion ORDER BY nombre'),
    organizaciones: await q('SELECT id_organizacion, nombre FROM organizaciones WHERE activa=1 ORDER BY nombre'),
    ciudadanos }); }));

// Ejemplares (tabla arboles)
const BASE = `SELECT a.id_arbol, a.codigo, a.id_especie, a.id_campana, a.id_municipio, a.id_estado_actual, a.fecha_plantacion, a.etapa_crecimiento_inicial,
  e.nombre_comun, e.tipo_planta, m.nombre municipio, es.nombre estado, en.id_entrega, CONCAT(c.nombre,' ',c.apellidos) ciudadano FROM arboles a
  JOIN especies e ON e.id_especie=a.id_especie JOIN municipios m ON m.id_municipio=a.id_municipio JOIN estados_salud es ON es.id_estado=a.id_estado_actual
  LEFT JOIN entregas en ON en.id_arbol=a.id_arbol LEFT JOIN ciudadanos c ON c.id_ciudadano=en.id_ciudadano`;
app.get('/api/arboles', ok(async (req, res) => { const { buscar = '', estado = '' } = req.query, l = `%${buscar}%`;
  res.json(await q(`${BASE} WHERE a.activo=1${scArbol(req)} AND (a.codigo LIKE ? OR e.nombre_comun LIKE ? OR c.nombre LIKE ?) AND (?='' OR a.id_estado_actual=?) ORDER BY a.id_arbol DESC LIMIT 300`, [l, l, l, estado, estado])); }));
// Vista previa del código que se le asignará al ejemplar (sin crearlo)
app.get('/api/codigo', ok(async (req, res) => { const { id_especie, id_municipio } = req.query;
  if (!id_especie || !id_municipio) throw bad('Elige especie y municipio.');
  res.json({ codigo: await codigoPara(pool, Number(id_especie), Number(id_municipio)) }); }));
// El código se genera solo en el servidor, dentro de una transacción, para que no se duplique
app.post('/api/arboles', ok(async (req, res) => { const b = req.body, cn = await pool.getConnection();
  try { await cn.beginTransaction();
    const [[es]] = await cn.query('SELECT 1 x FROM especies WHERE id_especie=? AND activo=1', [b.id_especie]); if (!es) throw bad('La especie no existe o está dada de baja.');
    const [[mu]] = await cn.query('SELECT 1 x FROM municipios WHERE id_municipio=?', [b.id_municipio]); if (!mu) throw bad('El municipio no existe.');
    let camp = nz(b.id_campana);
    if (req.user.org) { if (!camp) throw bad('Elige la campaña del ejemplar.');
      const [[cm]] = await cn.query('SELECT 1 x FROM campanas WHERE id_campana=? AND id_organizacion=? AND activo=1', [camp, req.user.org]); if (!cm) throw bad('Esa campaña no es de tu organización.'); }
    else if (camp) { const [[cm]] = await cn.query('SELECT 1 x FROM campanas WHERE id_campana=? AND activo=1', [camp]); if (!cm) throw bad('La campaña no existe o está dada de baja.'); }
    const codigo = await codigoPara(cn, b.id_especie, b.id_municipio);
    const [r] = await cn.query(`INSERT INTO arboles (codigo,id_especie,id_campana,id_municipio,fecha_plantacion,etapa_crecimiento_inicial,id_estado_actual) VALUES (?,?,?,?,?,?,${ESTADO('Sano')})`, [codigo, b.id_especie, camp, b.id_municipio, b.fecha_plantacion, nz(b.etapa_crecimiento_inicial)]);
    await cn.commit(); res.status(201).json({ id_arbol: r.insertId, codigo }); } catch (e) { await cn.rollback(); throw e; } finally { cn.release(); } }));
// El código no se cambia al editar: se asigna solo al registrar el ejemplar
app.put('/api/arboles/:id', soloAdmin, ok(async (req, res) => { const b = req.body;
  if (b.id_campana) { const [[cm]] = await q('SELECT 1 x FROM campanas WHERE id_campana=? AND activo=1', [b.id_campana]); if (!cm) throw bad('La campaña no existe o está dada de baja.'); }
  await q('UPDATE arboles SET id_especie=?,id_campana=?,id_municipio=?,fecha_plantacion=?,etapa_crecimiento_inicial=? WHERE id_arbol=?', [b.id_especie, nz(b.id_campana), b.id_municipio, b.fecha_plantacion, nz(b.etapa_crecimiento_inicial), req.params.id]); res.json({ ok: true }); }));
// Baja lógica: el ejemplar sigue en la base (activo=0), solo deja de aparecer en la página
app.delete('/api/arboles/:id', soloAdmin, ok(async (req, res) => { await q('UPDATE arboles SET activo=0 WHERE id_arbol=?', [req.params.id]); res.json({ ok: true }); }));

// Lotes: un lote genera N ejemplares, cada uno con su código automático
// (especie + consecutivo + municipio, por ejemplo 601-Q, 602-Q...)
app.get('/api/lotes', ok(async (req, res) => res.json(await q(`SELECT l.*, c.nombre campana, e.nombre_comun especie FROM lotes l LEFT JOIN campanas c ON c.id_campana=l.id_campana JOIN especies e ON e.id_especie=l.id_especie WHERE l.activo=1${scArbol(req, 'l')} ORDER BY l.id_lote DESC`))));
app.post('/api/lotes', ok(async (req, res) => { const b = req.body, n = Number(b.cantidad);
  if (!b.id_especie || !b.id_municipio || !Number.isInteger(n) || n < 1 || n > 1000) throw bad('Revisa especie, municipio y cantidad (1 a 1000 ejemplares por lote).');
  if (!b.fecha_llegada) throw bad('La fecha de llegada es obligatoria.');
  if (req.user.org && !b.id_campana) throw bad('Elige la campaña del lote.');
  const cn = await pool.getConnection();
  try { await cn.beginTransaction();
    const [[es]] = await cn.query('SELECT 1 x FROM especies WHERE id_especie=? AND activo=1', [b.id_especie]); if (!es) throw bad('La especie no existe o está dada de baja.');
    const [[mu]] = await cn.query('SELECT nombre FROM municipios WHERE id_municipio=?', [b.id_municipio]); if (!mu) throw bad('El municipio no existe.');
    if (b.id_campana) { const [[cm]] = await cn.query('SELECT 1 x FROM campanas WHERE id_campana=? AND activo=1' + (req.user.org ? ` AND id_organizacion=${Number(req.user.org)}` : ''), [b.id_campana]); if (!cm) throw bad(req.user.org ? 'Esa campaña no es de tu organización.' : 'La campaña no existe o está dada de baja.'); }
    const [[est]] = await cn.query(`SELECT id_estado FROM estados_salud WHERE nombre='Sano'`);
    const [r] = await cn.query('INSERT INTO lotes (id_campana,id_especie,cantidad,fecha_llegada,fecha_entrega,notas) VALUES (?,?,?,?,?,?)',
      [nz(b.id_campana), b.id_especie, n, b.fecha_llegada, nz(b.fecha_entrega), nz(b.notas)]);
    const idLote = r.insertId, vals = [], ini = iniciales(mu.nombre);
    const [[cnt]] = await cn.query('SELECT COUNT(*) n FROM arboles WHERE id_especie=?', [b.id_especie]);
    for (let i = 1; i <= n; i++) vals.push([`${b.id_especie}${String(cnt.n + i).padStart(2, '0')}-${ini}`, b.id_especie, nz(b.id_campana), b.id_municipio, b.fecha_llegada, idLote, est.id_estado]);
    await cn.query('INSERT INTO arboles (codigo,id_especie,id_campana,id_municipio,fecha_plantacion,id_lote,id_estado_actual) VALUES ?', [vals]);
    await cn.commit(); res.status(201).json({ id_lote: idLote, creados: n }); } catch (e) { await cn.rollback(); throw e; } finally { cn.release(); } }));

// Especies: catálogo compartido, solo lectura para usuarios de campaña
const eCampos = b => { if (!String(b.nombre_comun || '').trim()) throw bad('El nombre común es obligatorio.'); return [b.nombre_comun.trim(), nz(b.nombre_cientifico), nz(b.tipo_planta), nz(b.cuidado_riego), nz(b.cuidado_luz), nz(b.cuidado_notas)]; };
app.get('/api/especies', ok(async (req, res) => { const sc = req.user.org ? ` AND a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=${Number(req.user.org)})` : '';
  res.json(await q(`SELECT e.*, (SELECT COUNT(*) FROM arboles a WHERE a.id_especie=e.id_especie AND a.activo=1${sc}) ejemplares FROM especies e WHERE e.activo=1 ORDER BY e.nombre_comun`)); }));
app.post('/api/especies', soloAdmin, ok(async (req, res) => { const r = await q('INSERT INTO especies (nombre_comun,nombre_cientifico,tipo_planta,cuidado_riego,cuidado_luz,cuidado_notas) VALUES (?,?,?,?,?,?)', eCampos(req.body)); res.status(201).json({ id: r.insertId }); }));
app.put('/api/especies/:id', soloAdmin, ok(async (req, res) => { await q('UPDATE especies SET nombre_comun=?,nombre_cientifico=?,tipo_planta=?,cuidado_riego=?,cuidado_luz=?,cuidado_notas=? WHERE id_especie=?', [...eCampos(req.body), req.params.id]); res.json({ ok: true }); }));
// Baja lógica: la especie sigue en la base (activo=0), solo deja de aparecer en la página
app.delete('/api/especies/:id', soloAdmin, ok(async (req, res) => { await q('UPDATE especies SET activo=0 WHERE id_especie=?', [req.params.id]); res.json({ ok: true }); }));

// Organizaciones aliadas: solo el equipo administrador las registra
// (soloAdmin); los usuarios de campaña ni siquiera ven esta sección.
app.get('/api/organizaciones', soloAdmin, ok(async (req, res) => res.json(await q(`SELECT o.*, t.nombre tipo, m.nombre municipio FROM organizaciones o JOIN tipos_organizacion t ON t.id_tipo_organizacion=o.id_tipo_organizacion JOIN municipios m ON m.id_municipio=o.id_municipio WHERE o.activa=1 ORDER BY o.nombre`))));
const oCampos = b => { if (!String(b.nombre || '').trim() || !b.id_tipo_organizacion || !b.id_municipio) throw bad('Nombre, tipo y municipio son obligatorios.'); return [b.id_tipo_organizacion, b.id_municipio, b.nombre.trim(), nz(b.correo_contacto), nz(b.telefono)]; };
app.post('/api/organizaciones', soloAdmin, ok(async (req, res) => { const r = await q('INSERT INTO organizaciones (id_tipo_organizacion,id_municipio,nombre,correo_contacto,telefono) VALUES (?,?,?,?,?)', oCampos(req.body)); res.status(201).json({ id: r.insertId }); }));
app.put('/api/organizaciones/:id', soloAdmin, ok(async (req, res) => { await q('UPDATE organizaciones SET id_tipo_organizacion=?,id_municipio=?,nombre=?,correo_contacto=?,telefono=? WHERE id_organizacion=?', [...oCampos(req.body), req.params.id]); res.json({ ok: true }); }));
// Baja lógica (la columna se llama `activa` en esta tabla)
app.delete('/api/organizaciones/:id', soloAdmin, ok(async (req, res) => { await q('UPDATE organizaciones SET activa=0 WHERE id_organizacion=?', [req.params.id]); res.json({ ok: true }); }));

// Municipios: solo el equipo administrador los registra (soloAdmin); los
// usuarios de campaña ni siquiera ven esta sección. Un municipio nuevo
// aparece solo en los desplegables de ejemplar, lote y organización, porque
// se cargan desde /api/catalogos, y el código automático toma sus iniciales
// del nombre (Corregidora → C, San Juan del Río → SJDR).
app.get('/api/municipios', soloAdmin, ok(async (req, res) => res.json(await q('SELECT id_municipio, nombre, clave_inegi FROM municipios ORDER BY nombre'))));
app.post('/api/municipios', soloAdmin, ok(async (req, res) => { const b = req.body;
  if (!String(b.nombre || '').trim()) throw bad('El nombre del municipio es obligatorio.');
  const clave = String(b.clave_inegi || '').trim() || null;
  if (clave && clave.length !== 3) throw bad('La clave INEGI debe tener 3 caracteres.');
  const r = await q('INSERT INTO municipios (nombre, clave_inegi) VALUES (?,?)', [b.nombre.trim(), clave]); res.status(201).json({ id: r.insertId }); }));

// Usuarios: solo el equipo administrador los registra. Un usuario con organización
// es un "usuario de campaña" (rol 2): al entrar solo ve los datos de su organización.
// Sin organización es administrador (rol 1) y ve todo.
app.get('/api/usuarios', soloAdmin, ok(async (req, res) => res.json(await q(`SELECT u.id_usuario, u.nombre, u.apellidos, u.correo, u.id_rol, r.nombre rol, u.id_organizacion, o.nombre organizacion, u.activo, u.fecha_registro FROM usuarios u JOIN roles r ON r.id_rol=u.id_rol LEFT JOIN organizaciones o ON o.id_organizacion=u.id_organizacion ORDER BY u.activo DESC, u.nombre`))));
const uCampos = b => { if (!String(b.nombre || '').trim() || !String(b.apellidos || '').trim() || !/^\S+@\S+\.\S+$/.test(String(b.correo || '').trim())) throw bad('Escribe nombre, apellidos y un correo válido.'); return [b.nombre.trim(), b.apellidos.trim(), b.correo.trim().toLowerCase(), nz(b.id_organizacion)]; };
app.post('/api/usuarios', soloAdmin, ok(async (req, res) => { const b = req.body, v = uCampos(b);
  if (!String(b.password || '') || String(b.password).length < 6) throw bad('La contraseña debe tener al menos 6 caracteres.');
  const hash = await bcrypt.hash(String(b.password), 10), rol = v[3] ? 2 : 1;
  const r = await q('INSERT INTO usuarios (id_rol,id_organizacion,nombre,apellidos,correo,password_hash) VALUES (?,?,?,?,?,?)', [rol, v[3], v[0], v[1], v[2], hash]); res.status(201).json({ id: r.insertId }); }));
app.put('/api/usuarios/:id', soloAdmin, ok(async (req, res) => { const b = req.body, v = uCampos(b), rol = v[3] ? 2 : 1;
  if (b.password) { const hash = await bcrypt.hash(String(b.password), 10); await q('UPDATE usuarios SET id_rol=?,id_organizacion=?,nombre=?,apellidos=?,correo=?,password_hash=? WHERE id_usuario=?', [rol, v[3], v[0], v[1], v[2], hash, req.params.id]); }
  else await q('UPDATE usuarios SET id_rol=?,id_organizacion=?,nombre=?,apellidos=?,correo=? WHERE id_usuario=?', [rol, v[3], v[0], v[1], v[2], req.params.id]);
  res.json({ ok: true }); }));
app.patch('/api/usuarios/:id/activo', soloAdmin, ok(async (req, res) => { await q('UPDATE usuarios SET activo=1-activo WHERE id_usuario=?', [req.params.id]); res.json({ ok: true }); }));
// Baja lógica: el usuario sigue en la base (activo=0), solo deja de poder entrar
app.delete('/api/usuarios/:id', soloAdmin, ok(async (req, res) => { await q('UPDATE usuarios SET activo=0 WHERE id_usuario=?', [req.params.id]); res.json({ ok: true }); }));

// Ciudadanos
const cCampos = b => { if (!String(b.nombre || '').trim() || !String(b.apellidos || '').trim() || !/^\S+@\S+\.\S+$/.test(String(b.correo || '').trim())) throw bad('Escribe nombre, apellidos y un correo válido.'); return [b.nombre.trim(), b.apellidos.trim(), b.correo.trim().toLowerCase(), nz(b.telefono)]; };
app.get('/api/ciudadanos', ok(async (req, res) => { const org = req.user.org ? Number(req.user.org) : null;
  const sc = org ? ` AND a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=${org})` : '';
  const scEx = org ? ` AND EXISTS (SELECT 1 FROM entregas en JOIN arboles a ON a.id_arbol=en.id_arbol WHERE en.id_ciudadano=c.id_ciudadano AND a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=${org}))` : '';
  res.json(await q(`SELECT c.*, (SELECT COUNT(*) FROM entregas e JOIN arboles a ON a.id_arbol=e.id_arbol WHERE e.id_ciudadano=c.id_ciudadano${sc}) entregas FROM ciudadanos c WHERE 1=1${scEx} ORDER BY c.activo DESC, c.nombre`)); }));
app.post('/api/ciudadanos', ok(async (req, res) => { const r = await q('INSERT INTO ciudadanos (nombre,apellidos,correo,telefono) VALUES (?,?,?,?)', cCampos(req.body)); res.status(201).json({ id: r.insertId }); }));
app.put('/api/ciudadanos/:id', soloAdmin, ok(async (req, res) => { await q('UPDATE ciudadanos SET nombre=?,apellidos=?,correo=?,telefono=? WHERE id_ciudadano=?', [...cCampos(req.body), req.params.id]); res.json({ ok: true }); }));
app.patch('/api/ciudadanos/:id/activo', soloAdmin, ok(async (req, res) => { await q('UPDATE ciudadanos SET activo=1-activo WHERE id_ciudadano=?', [req.params.id]); res.json({ ok: true }); }));
// Baja lógica: el ciudadano sigue en la base (activo=0), solo deja de aparecer en la página
app.delete('/api/ciudadanos/:id', soloAdmin, ok(async (req, res) => { await q('UPDATE ciudadanos SET activo=0 WHERE id_ciudadano=?', [req.params.id]); res.json({ ok: true }); }));

// Entrega (con foto inicial) y seguimiento
app.post('/api/entregas', ok(async (req, res) => { const b = req.body, foto = guardarFoto(b.foto), cn = await pool.getConnection();
  try { await cn.beginTransaction();
    if (req.user.org) { const [[a]] = await cn.query('SELECT 1 x FROM arboles a WHERE a.id_arbol=? AND a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=?)', [b.id_arbol, req.user.org]); if (!a) throw bad('Ese ejemplar no es de tu campaña.'); }
    const [[c]] = await cn.query('SELECT activo FROM ciudadanos WHERE id_ciudadano=?', [b.id_ciudadano]); if (!c || !c.activo) throw bad('El ciudadano no existe o está dado de baja.');
    const [[ya]] = await cn.query('SELECT 1 x FROM entregas WHERE id_arbol=?', [b.id_arbol]); if (ya) throw bad('Este ejemplar ya fue entregado.');
    await cn.query('INSERT INTO entregas (id_arbol,id_ciudadano,id_usuario,fecha_entrega,observaciones) VALUES (?,?,?,?,?)', [b.id_arbol, b.id_ciudadano, req.user.id, b.fecha_entrega, nz(b.observaciones)]);
    const [r] = await cn.query(`INSERT INTO revisiones (id_arbol,id_usuario,id_estado,fecha_revision,observaciones) VALUES (?,?,${ESTADO('Sano')},?,'Entrega al ciudadano')`, [b.id_arbol, req.user.id, b.fecha_entrega]);
    if (foto) await cn.query("INSERT INTO fotos_revision (id_revision,ruta_archivo,descripcion) VALUES (?,?,'Foto al momento de la entrega')", [r.insertId, foto]);
    await cn.commit(); res.status(201).json({ ok: true }); } catch (e) { await cn.rollback(); throw e; } finally { cn.release(); } }));
app.get('/api/seguimiento', ok(async (req, res) => res.json(await q(`SELECT en.id_entrega, en.id_arbol, en.fecha_entrega, DATEDIFF(CURDATE(), en.fecha_entrega) dias, a.codigo, e.nombre_comun, e.tipo_planta,
  e.cuidado_riego, e.cuidado_luz, e.cuidado_notas, CONCAT(c.nombre,' ',c.apellidos) ciudadano, c.correo, c.telefono, es.nombre estado, es.esta_vivo, a.id_estado_actual,
  (SELECT MIN(r.fecha_revision) FROM revisiones r WHERE r.id_arbol=a.id_arbol AND r.id_estado=${ESTADO('Muerto')}) fecha_muerte,
  (SELECT MAX(r.fecha_revision) FROM revisiones r WHERE r.id_arbol=a.id_arbol) ultima
  FROM entregas en JOIN arboles a ON a.id_arbol=en.id_arbol JOIN especies e ON e.id_especie=a.id_especie JOIN ciudadanos c ON c.id_ciudadano=en.id_ciudadano
  JOIN estados_salud es ON es.id_estado=a.id_estado_actual WHERE a.activo=1${scArbol(req)} ORDER BY es.esta_vivo, en.fecha_entrega DESC`))));
app.get('/api/arboles/:id/revisiones', ok(async (req, res) => {
  if (req.user.org) { const [[a]] = await q('SELECT 1 x FROM arboles a WHERE a.id_arbol=? AND a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=?)', [req.params.id, req.user.org]); if (!a) throw bad('Ese ejemplar no es de tu campaña.'); }
  const rs = await q(`SELECT r.id_revision, r.fecha_revision, es.nombre estado, r.etapa_crecimiento, r.forma_plantacion, r.riego, r.exposicion_sol, r.cuidado_adecuado, r.observaciones,
  CONCAT(u.nombre,' ',u.apellidos) revisor FROM revisiones r JOIN estados_salud es ON es.id_estado=r.id_estado JOIN usuarios u ON u.id_usuario=r.id_usuario WHERE r.id_arbol=? ORDER BY r.fecha_revision DESC, r.id_revision DESC`, [req.params.id]);
  const fs_ = rs.length ? await q('SELECT id_revision, ruta_archivo FROM fotos_revision WHERE id_revision IN (?)', [rs.map(r => r.id_revision)]) : [];
  res.json(rs.map(r => ({ ...r, fotos: fs_.filter(f => f.id_revision === r.id_revision).map(f => f.ruta_archivo) }))); }));
app.post('/api/arboles/:id/revisiones', ok(async (req, res) => { const b = req.body, foto = guardarFoto(b.foto), cn = await pool.getConnection();
  try { await cn.beginTransaction();
    if (req.user.org) { const [[a]] = await cn.query('SELECT 1 x FROM arboles a WHERE a.id_arbol=? AND a.id_campana IN (SELECT id_campana FROM campanas WHERE id_organizacion=?)', [req.params.id, req.user.org]); if (!a) throw bad('Ese ejemplar no es de tu campaña.'); }
    const [r] = await cn.query('INSERT INTO revisiones (id_arbol,id_usuario,id_estado,fecha_revision,etapa_crecimiento,forma_plantacion,riego,exposicion_sol,cuidado_adecuado,observaciones) VALUES (?,?,?,?,?,?,?,?,?,?)',
      [req.params.id, req.user.id, b.id_estado, b.fecha_revision, nz(b.etapa_crecimiento), nz(b.forma_plantacion), nz(b.riego), nz(b.exposicion_sol), nz(b.cuidado_adecuado), nz(b.observaciones)]);
    if (foto) await cn.query("INSERT INTO fotos_revision (id_revision,ruta_archivo,descripcion) VALUES (?,?,'Foto de seguimiento')", [r.insertId, foto]);
    await cn.commit(); res.status(201).json({ ok: true }); } catch (e) { await cn.rollback(); throw e; } finally { cn.release(); } }));

app.use(express.static('public'));
app.listen(process.env.PORT || 3000, () => console.log('ArboRed en puerto ' + (process.env.PORT || 3000)));
