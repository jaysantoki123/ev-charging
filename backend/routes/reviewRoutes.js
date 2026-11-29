const express = require('express');
const router = express.Router();
const reviewController = require('../controllers/reviewController');
const { authenticateToken } = require('../middleware/authMiddleware');

router.get('/', reviewController.listReviews);
router.post('/', authenticateToken, reviewController.createReview);
router.post('/:id/reply', authenticateToken, reviewController.replyToReview);

module.exports = router;
