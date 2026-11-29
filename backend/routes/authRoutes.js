const express = require('express');
const router = express.Router();
const authController = require('../controllers/authController');
const { authenticateToken, optionalAuth } = require('../middleware/authMiddleware');

router.post('/auth/login', authController.login);
router.post('/auth/register', authController.register);
router.post('/auth/forgot-password', authController.forgotPassword);
router.post('/auth/verify-otp', authController.verifyOtp);
router.post('/auth/reset-password', authController.resetPassword);
router.post('/auth/token', optionalAuth, authController.refreshToken);
router.post('/auth/refresh-token', optionalAuth, authController.refreshToken);
router.get('/auth/verify-token', authenticateToken, authController.verifyToken);
router.get('/auth/me', authenticateToken, authController.me);
router.get('/users/:id', authenticateToken, authController.getProfile);
router.put('/users/:id', authenticateToken, authController.updateProfile);

module.exports = router;
