require('dotenv').config();
const express = require('express');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('./db');

const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) throw new Error('JWT_SECRET belum diatur');

const app = express();
app.use(cors());
app.use(express.json());

const wrap = (fn) => (req, res, next) => fn(req, res, next).catch(next);
const signToken = (user) => jwt.sign({ id: user.id }, JWT_SECRET, { expiresIn: '30d' });

function auth(req, res, next) {
  const h = req.headers.authorization || '';
  const token = h.startsWith('Bearer ') ? h.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'Belum login' });
  try {
    req.userId = jwt.verify(token, JWT_SECRET).id;
    next();
  } catch {
    res.status(401).json({ error: 'Sesi tidak valid, silakan login ulang' });
  }
}

app.get('/health', (_req, res) => res.json({ ok: true }));

// ---------- AUTH ----------
app.post('/auth/register', wrap(async (req, res) => {
  const { name, email, password } = req.body || {};
  if (!name || !email || !password) return res.status(400).json({ error: 'Nama, email, dan password wajib diisi' });
  if (password.length < 6) return res.status(400).json({ error: 'Password minimal 6 karakter' });
  const hash = await bcrypt.hash(password, 10);
  try {
    const { rows } = await pool.query(
      'INSERT INTO users (name, email, password_hash) VALUES ($1, lower($2), $3) RETURNING id, name, email',
      [name.trim(), email.trim(), hash]
    );
    res.status(201).json({ token: signToken(rows[0]), user: rows[0] });
  } catch (e) {
    if (e.code === '23505') return res.status(409).json({ error: 'Email sudah terdaftar' });
    throw e;
  }
}));

app.post('/auth/login', wrap(async (req, res) => {
  const { email, password } = req.body || {};
  if (!email || !password) return res.status(400).json({ error: 'Email dan password wajib diisi' });
  const { rows } = await pool.query('SELECT * FROM users WHERE email = lower($1)', [email.trim()]);
  const u = rows[0];
  if (!u || !(await bcrypt.compare(password, u.password_hash))) {
    return res.status(401).json({ error: 'Email atau password salah' });
  }
  res.json({ token: signToken(u), user: { id: u.id, name: u.name, email: u.email } });
}));

// ---------- TASKS ----------
// GET /tasks?from=ISO&to=ISO&project_id=1
app.get('/tasks', auth, wrap(async (req, res) => {
  const { from, to, project_id } = req.query;
  const where = ['user_id = $1'];
  const vals = [req.userId];
  if (from) { vals.push(from); where.push(`due_at >= $${vals.length}`); }
  if (to) { vals.push(to); where.push(`due_at < $${vals.length}`); }
  if (project_id) { vals.push(project_id); where.push(`project_id = $${vals.length}`); }
  const { rows } = await pool.query(
    `SELECT * FROM tasks WHERE ${where.join(' AND ')}
     ORDER BY is_done ASC, due_has_time DESC, due_at ASC NULLS LAST, priority ASC, id ASC`,
    vals
  );
  res.json(rows);
}));

app.post('/tasks', auth, wrap(async (req, res) => {
  const { title, notes, priority = 3, due_at = null, due_has_time = false, project_id = null } = req.body || {};
  if (!title || !String(title).trim()) return res.status(400).json({ error: 'Judul tugas wajib diisi' });
  const { rows } = await pool.query(
    `INSERT INTO tasks (user_id, title, notes, priority, due_at, due_has_time, project_id)
     VALUES ($1,$2,$3,$4,$5,$6,$7) RETURNING *`,
    [req.userId, String(title).trim(), notes || null, priority, due_at, due_has_time, project_id]
  );
  res.status(201).json(rows[0]);
}));

app.patch('/tasks/:id', auth, wrap(async (req, res) => {
  const allowed = ['title', 'notes', 'priority', 'due_at', 'due_has_time', 'is_done', 'project_id'];
  const sets = [];
  const vals = [];
  for (const k of allowed) {
    if (k in req.body) { vals.push(req.body[k]); sets.push(`${k} = $${vals.length}`); }
  }
  if ('is_done' in req.body) sets.push(req.body.is_done ? 'completed_at = now()' : 'completed_at = NULL');
  if (!sets.length) return res.status(400).json({ error: 'Tidak ada data yang diubah' });
  vals.push(req.params.id, req.userId);
  const { rows } = await pool.query(
    `UPDATE tasks SET ${sets.join(', ')} WHERE id = $${vals.length - 1} AND user_id = $${vals.length} RETURNING *`,
    vals
  );
  if (!rows[0]) return res.status(404).json({ error: 'Tugas tidak ditemukan' });
  res.json(rows[0]);
}));

app.delete('/tasks/:id', auth, wrap(async (req, res) => {
  const r = await pool.query('DELETE FROM tasks WHERE id = $1 AND user_id = $2', [req.params.id, req.userId]);
  if (!r.rowCount) return res.status(404).json({ error: 'Tugas tidak ditemukan' });
  res.json({ ok: true });
}));

// ---------- PROJECTS ----------
app.get('/projects', auth, wrap(async (req, res) => {
  const { rows } = await pool.query(
    `SELECT p.*, count(t.id) FILTER (WHERE NOT t.is_done)::int AS open_count
     FROM projects p LEFT JOIN tasks t ON t.project_id = p.id
     WHERE p.user_id = $1 GROUP BY p.id ORDER BY p.created_at`,
    [req.userId]
  );
  res.json(rows);
}));

app.post('/projects', auth, wrap(async (req, res) => {
  const { name, color = '#4F46E5' } = req.body || {};
  if (!name || !String(name).trim()) return res.status(400).json({ error: 'Nama proyek wajib diisi' });
  const { rows } = await pool.query(
    'INSERT INTO projects (user_id, name, color) VALUES ($1,$2,$3) RETURNING *, 0 AS open_count',
    [req.userId, String(name).trim(), color]
  );
  res.status(201).json(rows[0]);
}));

app.delete('/projects/:id', auth, wrap(async (req, res) => {
  const r = await pool.query('DELETE FROM projects WHERE id = $1 AND user_id = $2', [req.params.id, req.userId]);
  if (!r.rowCount) return res.status(404).json({ error: 'Proyek tidak ditemukan' });
  res.json({ ok: true });
}));

// ---------- STATS ----------
// GET /stats?tz=Asia/Jakarta
app.get('/stats', auth, wrap(async (req, res) => {
  const tz = req.query.tz || 'Asia/Jakarta';
  const totals = await pool.query(
    `SELECT count(*)::int AS total, count(*) FILTER (WHERE is_done)::int AS done FROM tasks WHERE user_id = $1`,
    [req.userId]
  );
  const last7 = await pool.query(
    `SELECT to_char((now() AT TIME ZONE $2)::date - g, 'YYYY-MM-DD') AS day, count(t.id)::int AS count
     FROM generate_series(6, 0, -1) g
     LEFT JOIN tasks t ON t.user_id = $1 AND t.is_done
       AND (t.completed_at AT TIME ZONE $2)::date = (now() AT TIME ZONE $2)::date - g
     GROUP BY g ORDER BY g DESC`,
    [req.userId, tz]
  );
  res.json({ ...totals.rows[0], last7: last7.rows });
}));

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: 'Terjadi kesalahan pada server' });
});

const port = process.env.PORT || 3000;
app.listen(port, () => console.log(`API berjalan di port ${port}`));
