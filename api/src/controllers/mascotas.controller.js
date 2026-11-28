const pool = require('../config/db');

async function listar(req, res) {
  try {
    const { categoria, buscar } = req.query;
    let sql = `SELECT m.*, c.nombre AS categoria
               FROM mascotas m JOIN categorias c ON c.id = m.categoria_id
               WHERE 1=1`;
    const params = [];
    if (categoria) { sql += ' AND c.nombre = ?'; params.push(categoria); }
    if (buscar) { sql += ' AND (m.nombre LIKE ? OR m.raza LIKE ?)'; params.push(`%${buscar}%`, `%${buscar}%`); }
    sql += ' ORDER BY m.creado_en DESC';
    const [rows] = await pool.execute(sql, params);
    res.json(rows);
  } catch (error) {
    console.error(error);
    res.status(500).json({ mensaje: 'Error al consultar mascotas' });
  }
}

async function obtener(req, res) {
  try {
    const [rows] = await pool.execute(
      `SELECT m.*, c.nombre AS categoria FROM mascotas m
       JOIN categorias c ON c.id = m.categoria_id WHERE m.id = ?`,
      [req.params.id]
    );
    if (!rows.length) return res.status(404).json({ mensaje: 'Mascota no encontrada' });
    res.json(rows[0]);
  } catch (error) {
    res.status(500).json({ mensaje: 'Error al consultar mascota' });
  }
}

async function crear(req, res) {
  try {
    const { nombre, categoria_id, raza, edad, sexo, descripcion, imagen_url, estado } = req.body;
    if (!nombre || !categoria_id) return res.status(400).json({ mensaje: 'Nombre y categoría son obligatorios' });
    const [result] = await pool.execute(
      `INSERT INTO mascotas (nombre, categoria_id, raza, edad, sexo, descripcion, imagen_url, estado)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [nombre, categoria_id, raza || null, edad || 0, sexo || 'No especificado',
       descripcion || null, imagen_url || null, estado || 'Disponible']
    );
    res.status(201).json({ mensaje: 'Mascota creada', id: result.insertId });
  } catch (error) {
    console.error(error);
    res.status(500).json({ mensaje: 'Error al crear mascota' });
  }
}

async function actualizar(req, res) {
  try {
    const { nombre, categoria_id, raza, edad, sexo, descripcion, imagen_url, estado } = req.body;
    const [result] = await pool.execute(
      `UPDATE mascotas SET nombre=?, categoria_id=?, raza=?, edad=?, sexo=?,
       descripcion=?, imagen_url=?, estado=? WHERE id=?`,
      [nombre, categoria_id, raza || null, edad || 0, sexo || 'No especificado',
       descripcion || null, imagen_url || null, estado || 'Disponible', req.params.id]
    );
    if (!result.affectedRows) return res.status(404).json({ mensaje: 'Mascota no encontrada' });
    res.json({ mensaje: 'Mascota actualizada' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ mensaje: 'Error al actualizar mascota' });
  }
}

async function eliminar(req, res) {
  try {
    const [result] = await pool.execute('DELETE FROM mascotas WHERE id = ?', [req.params.id]);
    if (!result.affectedRows) return res.status(404).json({ mensaje: 'Mascota no encontrada' });
    res.json({ mensaje: 'Mascota eliminada' });
  } catch (error) {
    res.status(500).json({ mensaje: 'Error al eliminar mascota' });
  }
}

module.exports = { listar, obtener, crear, actualizar, eliminar };
