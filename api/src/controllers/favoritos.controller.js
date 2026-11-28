const pool = require('../config/db');

async function listar(req, res) {
  const [rows] = await pool.execute(
    `SELECT m.*, c.nombre AS categoria FROM favoritos f
     JOIN mascotas m ON m.id=f.mascota_id
     JOIN categorias c ON c.id=m.categoria_id
     WHERE f.usuario_id=? ORDER BY f.creado_en DESC`,
    [req.usuario.id]
  );
  res.json(rows);
}

async function agregar(req, res) {
  try {
    await pool.execute(
      'INSERT IGNORE INTO favoritos (usuario_id, mascota_id) VALUES (?, ?)',
      [req.usuario.id, req.body.mascota_id]
    );
    res.status(201).json({ mensaje: 'Mascota agregada a favoritos' });
  } catch (error) {
    res.status(500).json({ mensaje: 'No fue posible agregar favorito' });
  }
}

async function quitar(req, res) {
  await pool.execute(
    'DELETE FROM favoritos WHERE usuario_id=? AND mascota_id=?',
    [req.usuario.id, req.params.mascotaId]
  );
  res.json({ mensaje: 'Favorito eliminado' });
}

module.exports = { listar, agregar, quitar };
