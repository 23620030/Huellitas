const pool = require('../config/db');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

async function registrar(req, res) {
  try {
    const { nombre, correo, password, telefono, direccion } = req.body;
    if (!nombre || !correo || !password) {
      return res.status(400).json({ mensaje: 'Nombre, correo y contraseña son obligatorios' });
    }
    if (password.length < 6) {
      return res.status(400).json({ mensaje: 'La contraseña debe tener al menos 6 caracteres' });
    }
    const [existentes] = await pool.execute('SELECT id FROM usuarios WHERE correo = ?', [correo]);
    if (existentes.length) return res.status(409).json({ mensaje: 'El correo ya está registrado' });

    const hash = await bcrypt.hash(password, 10);
    const [result] = await pool.execute(
      'INSERT INTO usuarios (nombre, correo, password_hash, telefono, direccion) VALUES (?, ?, ?, ?, ?)',
      [nombre, correo, hash, telefono || null, direccion || null]
    );
    res.status(201).json({ mensaje: 'Usuario registrado', id: result.insertId });
  } catch (error) {
    console.error(error);
    res.status(500).json({ mensaje: 'No fue posible registrar el usuario' });
  }
}

async function iniciarSesion(req, res) {
  try {
    const { correo, password } = req.body;
    const [rows] = await pool.execute(
      'SELECT id, nombre, correo, password_hash, rol FROM usuarios WHERE correo = ?',
      [correo]
    );
    if (!rows.length) return res.status(401).json({ mensaje: 'Credenciales incorrectas' });

    const usuario = rows[0];
    const valido = await bcrypt.compare(password || '', usuario.password_hash);
    if (!valido) return res.status(401).json({ mensaje: 'Credenciales incorrectas' });

    const token = jwt.sign(
      { id: usuario.id, nombre: usuario.nombre, correo: usuario.correo, rol: usuario.rol },
      process.env.JWT_SECRET || 'dev_secret',
      { expiresIn: '8h' }
    );
    res.json({
      mensaje: 'Inicio de sesión correcto',
      token,
      usuario: { id: usuario.id, nombre: usuario.nombre, correo: usuario.correo, rol: usuario.rol }
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ mensaje: 'No fue posible iniciar sesión' });
  }
}

module.exports = { registrar, iniciarSesion };
