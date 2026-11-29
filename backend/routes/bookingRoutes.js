const express = require('express');
const router = express.Router();
const bookingController = require('../controllers/bookingController');
const { authenticateToken } = require('../middleware/authMiddleware');

router.get('/', authenticateToken, bookingController.listBookings);
router.post('/', authenticateToken, bookingController.createBooking);
router.patch('/:id/status', authenticateToken, bookingController.updateBookingStatus);

module.exports = router;
