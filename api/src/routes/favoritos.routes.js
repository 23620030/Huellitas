const router = require('express').Router();
const c = require('../controllers/favoritos.controller');
const { verificarToken } = require('../middlewares/auth');
router.get('/', verificarToken, c.listar);
router.post('/', verificarToken, c.agregar);
router.delete('/:mascotaId', verificarToken, c.quitar);
module.exports = router;
