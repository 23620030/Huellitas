const pool = require('../config/db');

async function crear(req, res) {
  try {
    const { mascota_id, motivo } = req.body;
    if (!mascota_id || !motivo) return res.status(400).json({ mensaje: 'Mascota y motivo son obligatorios' });
    const [mascota] = await pool.execute(
      "SELECT id FROM mascotas WHERE id = ? AND estado = 'Disponible'", [mascota_id]
    );
    if (!mascota.length) return res.status(400).json({ mensaje: 'La mascota no está disponible' });
    const [result] = await pool.execute(
      'INSERT INTO solicitudes (usuario_id, mascota_id, motivo) VALUES (?, ?, ?)',
      [req.usuario.id, mascota_id, motivo]
    );
    res.status(201).json({ mensaje: 'Solicitud enviada', id: result.insertId });
  } catch (error) {
    console.error(error);
    res.status(500).json({ mensaje: 'Error al crear solicitud' });
  }
}

async function listar(req, res) {
  try {
    const admin = req.usuario.rol === 'admin';
    const sql = `SELECT s.*, m.nombre AS mascota, u.nombre AS usuario
      FROM solicitudes s JOIN mascotas m ON m.id=s.mascota_id
      JOIN usuarios u ON u.id=s.usuario_id
      ${admin ? '' : 'WHERE s.usuario_id = ?'}
      ORDER BY s.fecha DESC`;
    const [rows] = await pool.execute(sql, admin ? [] : [req.usuario.id]);
    res.json(rows);
  } catch (error) {
    res.status(500).json({ mensaje: 'Error al consultar solicitudes' });
  }
}

async function cambiarEstado(req, res) {
  try {
    const { estado } = req.body;
    if (!['Pendiente', 'Aprobada', 'Rechazada'].includes(estado)) {
      return res.status(400).json({ mensaje: 'Estado no válido' });
    }
    const [result] = await pool.execute('UPDATE solicitudes SET estado=? WHERE id=?', [estado, req.params.id]);
    if (!result.affectedRows) return res.status(404).json({ mensaje: 'Solicitud no encontrada' });
    res.json({ mensaje: 'Estado actualizado' });
  } catch (error) {
    res.status(500).json({ mensaje: 'Error al actualizar solicitud' });
  }
}

module.exports = { crear, listar, cambiarEstado };
