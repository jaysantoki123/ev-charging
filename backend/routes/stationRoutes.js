const express = require('express');
const router = express.Router();
const stationController = require('../controllers/stationController');
const { authenticateToken } = require('../middleware/authMiddleware');

router.get('/', stationController.listStations);
router.get('/:id', stationController.getStationDetail);
router.post('/', authenticateToken, stationController.createStation);
router.put('/:id', authenticateToken, stationController.updateStation);
router.post('/favorite', authenticateToken, stationController.toggleFavorite);

module.exports = router;
