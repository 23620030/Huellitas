require('dotenv').config();
const express = require('express');
const cors = require('cors');

const authRoutes = require('./src/routes/auth.routes');
const mascotaRoutes = require('./src/routes/mascotas.routes');
const solicitudRoutes = require('./src/routes/solicitudes.routes');
const favoritoRoutes = require('./src/routes/favoritos.routes');

const app = express();
app.use(cors());
app.use(express.json());

app.get('/api/health', (req, res) => {
  res.json({ ok: true, mensaje: 'API Huellitas funcionando' });
});

app.use('/api/auth', authRoutes);
app.use('/api/mascotas', mascotaRoutes);
app.use('/api/solicitudes', solicitudRoutes);
app.use('/api/favoritos', favoritoRoutes);

app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ mensaje: 'Error interno del servidor' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Huellitas API escuchando en puerto ${PORT}`));
