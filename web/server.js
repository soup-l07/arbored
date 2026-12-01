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
  const [u] = await q('SELECT id_usuario, nombre, apellidos, password_hash FROM usuarios WHERE correo=? AND activo=1', [String(correo).trim().toLowerCase()]);
  if (!u || !(await bcrypt.compare(String(password), u.password_hash))) { r.n++; intentos.set(ip, r); return res.status(401).json({ error: 'Correo o contraseña incorrectos.' }); }
  intentos.delete(ip);
  const nombre = `${u.nombre} ${u.apellidos}`;
  res.setHeader('Set-Cookie', `arbored=${crear({ id: u.id_usuario, nombre, exp: Date.now() + 8 * 3600e3 })}; HttpOnly; SameSite=Strict; Path=/; Max-Age=28800`);
  res.json({ nombre });
}));
app.post('/api/logout', (req, res) => { res.setHeader('Set-Cookie', 'arbored=; HttpOnly; SameSite=Strict; Path=/; Max-Age=0'); res.json({ ok: true }); });
app.get('/api/sesion', (req, res) => { const s = leer(cookie(req)); s ? res.json({ nombre: s.nombre }) : res.status(401).json({ error: 'Sin sesión' }); });
app.use('/api', (req, res, next) => { const s = leer(cookie(req)); if (!s) return res.status(401).json({ error: 'Inicia sesión' }); req.user = s; next(); });


const UP = path.join(__dirname, 'uploads'); fs.mkdirSync(UP, { recursive: true });
const guardarFoto = d => { if (!d) return null; const m = /^data:image\/jpeg;base64,([A-Za-z0-9+/=]+)$/.exec(d); if (!m) throw bad('La foto debe ser JPG.');
  const b = Buffer.from(m[1], 'base64'); if (b.length > 3e6 || b[0] !== 0xFF || b[1] !== 0xD8) throw bad('Foto inválida o mayor a 3 MB.');
  const n = crypto.randomUUID() + '.jpg'; fs.writeFileSync(path.join(UP, n), b); return '/uploads/' + n; };
app.use('/uploads', (req, res, next) => leer(cookie(req)) ? next() : res.status(401).end(), express.static(UP));
const ESTADO = n => `(SELECT id_estado FROM estados_salud WHERE nombre='${n}')`;
const nz = v => (v === '' || v === undefined ? null : v);

app.get('/api/resumen', ok(async (req, res) => {
  const [t] = await q(`SELECT COUNT(*) total, COALESCE(SUM(es.esta_vivo),0) vivos, COALESCE(SUM(es.nombre='Enfermo'),0) enfermos, COALESCE(SUM(es.nombre='Muerto'),0) muertos FROM arboles a JOIN estados_salud es ON es.id_estado=a.id_estado_actual`);
  const [e] = await q('SELECT COUNT(*) n FROM entregas'); const [c] = await q('SELECT COUNT(*) n FROM ciudadanos WHERE activo=1');
  const [s] = await q('SELECT COUNT(*) n, COALESCE(SUM(superficie_ha),0) ha FROM sitios');
  const [d] = await q(`SELECT ROUND(AVG(x.d)) dias FROM (SELECT DATEDIFF(MIN(r.fecha_revision), en.fecha_entrega) d FROM entregas en JOIN revisiones r ON r.id_arbol=en.id_arbol AND r.id_estado=${ESTADO('Muerto')} GROUP BY en.id_entrega) x`);
  res.json({ total: t.total, vivos: Number(t.vivos), enfermos: Number(t.enfermos), muertos: Number(t.muertos), entregas: e.n, ciudadanos: c.n, sitios: s.n, hectareas: Number(s.ha), dias_muerte: d.dias,
    municipios: await q('SELECT m.nombre, COUNT(*) n FROM arboles a JOIN municipios m ON m.id_municipio=a.id_municipio GROUP BY m.nombre ORDER BY n DESC'),
    tipos: await q("SELECT COALESCE(e.tipo_planta,'sin clasificar') tipo, COUNT(*) n FROM arboles a JOIN especies e ON e.id_especie=a.id_especie GROUP BY tipo ORDER BY n DESC"),
    especies: await q('SELECT * FROM v_supervivencia_especie WHERE plantados>0 ORDER BY supervivencia_pct DESC, plantados DESC'),
    areas: await q('SELECT nombre, superficie_ha FROM sitios ORDER BY superficie_ha DESC') });
}));
app.get('/api/catalogos', ok(async (req, res) => res.json({
  especies: await q('SELECT id_especie, nombre_comun, tipo_planta FROM especies ORDER BY nombre_comun'),
  municipios: await q('SELECT id_municipio, nombre FROM municipios ORDER BY nombre'),
  estados: await q('SELECT id_estado, nombre FROM estados_salud'),
  ciudadanos: await q("SELECT id_ciudadano, CONCAT(nombre,' ',apellidos) AS nombre, correo FROM ciudadanos WHERE activo=1 ORDER BY nombre, apellidos") })));

// Ejemplares (tabla arboles)
const BASE = `SELECT a.id_arbol, a.codigo, a.id_especie, a.id_municipio, a.id_estado_actual, a.fecha_plantacion, a.etapa_crecimiento_inicial,
  e.nombre_comun, e.tipo_planta, m.nombre municipio, es.nombre estado, en.id_entrega, CONCAT(c.nombre,' ',c.apellidos) ciudadano FROM arboles a
  JOIN especies e ON e.id_especie=a.id_especie JOIN municipios m ON m.id_municipio=a.id_municipio JOIN estados_salud es ON es.id_estado=a.id_estado_actual
  LEFT JOIN entregas en ON en.id_arbol=a.id_arbol LEFT JOIN ciudadanos c ON c.id_ciudadano=en.id_ciudadano`;
const campos = b => [String(b.codigo || '').trim(), b.id_especie, b.id_municipio, b.fecha_plantacion, nz(b.etapa_crecimiento_inicial)];
app.get('/api/arboles', ok(async (req, res) => { const { buscar = '', estado = '' } = req.query, l = `%${buscar}%`;
  res.json(await q(`${BASE} WHERE (a.codigo LIKE ? OR e.nombre_comun LIKE ? OR c.nombre LIKE ?) AND (?='' OR a.id_estado_actual=?) ORDER BY a.id_arbol DESC LIMIT 300`, [l, l, l, estado, estado])); }));
app.post('/api/arboles', ok(async (req, res) => { const r = await q(`INSERT INTO arboles (codigo,id_especie,id_municipio,fecha_plantacion,etapa_crecimiento_inicial,id_estado_actual) VALUES (?,?,?,?,?,${ESTADO('Sano')})`, campos(req.body)); res.status(201).json({ id_arbol: r.insertId }); }));
app.put('/api/arboles/:id', ok(async (req, res) => { await q('UPDATE arboles SET codigo=?,id_especie=?,id_municipio=?,fecha_plantacion=?,etapa_crecimiento_inicial=? WHERE id_arbol=?', [...campos(req.body), req.params.id]); res.json({ ok: true }); }));
app.delete('/api/arboles/:id', ok(async (req, res) => { await q('DELETE FROM arboles WHERE id_arbol=?', [req.params.id]); res.json({ ok: true }); }));

// Especies
const eCampos = b => { if (!String(b.nombre_comun || '').trim()) throw bad('El nombre común es obligatorio.'); return [b.nombre_comun.trim(), nz(b.nombre_cientifico), nz(b.tipo_planta), nz(b.cuidado_riego), nz(b.cuidado_luz), nz(b.cuidado_notas)]; };
app.get('/api/especies', ok(async (req, res) => res.json(await q('SELECT e.*, (SELECT COUNT(*) FROM arboles a WHERE a.id_especie=e.id_especie) ejemplares FROM especies e ORDER BY e.nombre_comun'))));
app.post('/api/especies', ok(async (req, res) => { const r = await q('INSERT INTO especies (nombre_comun,nombre_cientifico,tipo_planta,cuidado_riego,cuidado_luz,cuidado_notas) VALUES (?,?,?,?,?,?)', eCampos(req.body)); res.status(201).json({ id: r.insertId }); }));
app.put('/api/especies/:id', ok(async (req, res) => { await q('UPDATE especies SET nombre_comun=?,nombre_cientifico=?,tipo_planta=?,cuidado_riego=?,cuidado_luz=?,cuidado_notas=? WHERE id_especie=?', [...eCampos(req.body), req.params.id]); res.json({ ok: true }); }));
app.delete('/api/especies/:id', ok(async (req, res) => { await q('DELETE FROM especies WHERE id_especie=?', [req.params.id]); res.json({ ok: true }); }));

// Ciudadanos
const cCampos = b => { if (!String(b.nombre || '').trim() || !String(b.apellidos || '').trim() || !/^\S+@\S+\.\S+$/.test(String(b.correo || '').trim())) throw bad('Escribe nombre, apellidos y un correo válido.'); return [b.nombre.trim(), b.apellidos.trim(), b.correo.trim().toLowerCase(), nz(b.telefono)]; };
app.get('/api/ciudadanos', ok(async (req, res) => res.json(await q('SELECT c.*, (SELECT COUNT(*) FROM entregas e WHERE e.id_ciudadano=c.id_ciudadano) entregas FROM ciudadanos c ORDER BY c.activo DESC, c.nombre'))));
app.post('/api/ciudadanos', ok(async (req, res) => { const r = await q('INSERT INTO ciudadanos (nombre,apellidos,correo,telefono) VALUES (?,?,?,?)', cCampos(req.body)); res.status(201).json({ id: r.insertId }); }));
app.put('/api/ciudadanos/:id', ok(async (req, res) => { await q('UPDATE ciudadanos SET nombre=?,apellidos=?,correo=?,telefono=? WHERE id_ciudadano=?', [...cCampos(req.body), req.params.id]); res.json({ ok: true }); }));
app.patch('/api/ciudadanos/:id/activo', ok(async (req, res) => { await q('UPDATE ciudadanos SET activo=1-activo WHERE id_ciudadano=?', [req.params.id]); res.json({ ok: true }); }));
app.delete('/api/ciudadanos/:id', ok(async (req, res) => { await q('DELETE FROM ciudadanos WHERE id_ciudadano=?', [req.params.id]); res.json({ ok: true }); }));

// Entrega (con foto inicial) y seguimiento
app.post('/api/entregas', ok(async (req, res) => { const b = req.body, foto = guardarFoto(b.foto), cn = await pool.getConnection();
  try { await cn.beginTransaction();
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
  JOIN estados_salud es ON es.id_estado=a.id_estado_actual ORDER BY es.esta_vivo, en.fecha_entrega DESC`))));
app.get('/api/arboles/:id/revisiones', ok(async (req, res) => { const rs = await q(`SELECT r.id_revision, r.fecha_revision, es.nombre estado, r.etapa_crecimiento, r.forma_plantacion, r.riego, r.exposicion_sol, r.cuidado_adecuado, r.observaciones,
  CONCAT(u.nombre,' ',u.apellidos) revisor FROM revisiones r JOIN estados_salud es ON es.id_estado=r.id_estado JOIN usuarios u ON u.id_usuario=r.id_usuario WHERE r.id_arbol=? ORDER BY r.fecha_revision DESC, r.id_revision DESC`, [req.params.id]);
  const fs_ = rs.length ? await q('SELECT id_revision, ruta_archivo FROM fotos_revision WHERE id_revision IN (?)', [rs.map(r => r.id_revision)]) : [];
  res.json(rs.map(r => ({ ...r, fotos: fs_.filter(f => f.id_revision === r.id_revision).map(f => f.ruta_archivo) }))); }));
app.post('/api/arboles/:id/revisiones', ok(async (req, res) => { const b = req.body, foto = guardarFoto(b.foto), cn = await pool.getConnection();
  try { await cn.beginTransaction();
    const [r] = await cn.query('INSERT INTO revisiones (id_arbol,id_usuario,id_estado,fecha_revision,etapa_crecimiento,forma_plantacion,riego,exposicion_sol,cuidado_adecuado,observaciones) VALUES (?,?,?,?,?,?,?,?,?,?)',
      [req.params.id, req.user.id, b.id_estado, b.fecha_revision, nz(b.etapa_crecimiento), nz(b.forma_plantacion), nz(b.riego), nz(b.exposicion_sol), nz(b.cuidado_adecuado), nz(b.observaciones)]);
    if (foto) await cn.query("INSERT INTO fotos_revision (id_revision,ruta_archivo,descripcion) VALUES (?,?,'Foto de seguimiento')", [r.insertId, foto]);
    await cn.commit(); res.status(201).json({ ok: true }); } catch (e) { await cn.rollback(); throw e; } finally { cn.release(); } }));

app.use(express.static('public'));
app.listen(process.env.PORT || 3000, () => console.log('ArboRed en puerto ' + (process.env.PORT || 3000)));
