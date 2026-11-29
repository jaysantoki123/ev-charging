const express = require('express');
const router = express.Router();
const chargerController = require('../controllers/chargerController');
const { authenticateToken } = require('../middleware/authMiddleware');

router.get('/', chargerController.listChargers);
router.post('/', authenticateToken, chargerController.createCharger);
router.put('/:id', authenticateToken, chargerController.updateCharger);
router.patch('/:id/status', authenticateToken, chargerController.toggleChargerStatus);

module.exports = router;
