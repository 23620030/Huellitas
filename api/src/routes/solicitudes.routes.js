const router = require('express').Router();
const c = require('../controllers/solicitudes.controller');
const { verificarToken, soloAdmin } = require('../middlewares/auth');
router.get('/', verificarToken, c.listar);
router.post('/', verificarToken, c.crear);
router.patch('/:id/estado', verificarToken, soloAdmin, c.cambiarEstado);
module.exports = router;
