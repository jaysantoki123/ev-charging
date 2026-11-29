const bcrypt = require('bcryptjs');
const UserModel = require('../models/userModel');
const NotificationModel = require('../models/notificationModel');
const OtpModel = require('../models/otpModel');
const { signToken } = require('../middleware/authMiddleware');

exports.login = async (req, res) => {
  try {
    const email = (req.body.email || '').trim();
    const password = req.body.password || '';
    const role = req.body.role || null;

    if (!email || !password) {
      return res.status(400).json({ success: false, message: 'Email and password are required.' });
    }

    const user = await UserModel.findByEmail(email);
    if (!user) {
      return res.status(401).json({ success: false, message: 'Invalid email or password.' });
    }

    const normalizedHash = user.password_hash.replace(/^\$2y\$/, '$2a$');
    const isMatch = await bcrypt.compare(password, normalizedHash);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Invalid email or password.' });
    }

    if (role && user.role !== role) {
      return res.status(403).json({
        success: false,
        message: `This account is registered as ${user.role}, not ${role}.`,
      });
    }

    delete user.password_hash;
    const token = signToken(user);
    res.json({
      success: true,
      message: 'Login successful.',
      token,
      token_type: 'Bearer',
      expires_in: '7d',
      data: user,
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.register = async (req, res) => {
  try {
    const name = (req.body.name || '').trim();
    const email = (req.body.email || '').trim();
    const password = req.body.password || '';
    const role = req.body.role === 'owner' ? 'owner' : 'driver';
    const companyName = (req.body.company_name || '').trim() || null;
    const phone = (req.body.phone || '').trim() || '+91 98765 43210';
    const vehicleName = (req.body.vehicle_name || '').trim() || 'Tesla Model 3 Long Range';

    if (!name || !email || !password) {
      return res.status(400).json({ success: false, message: 'Name, email, and password are required.' });
    }

    const existing = await UserModel.findByEmail(email);
    if (existing) {
      return res.status(409).json({ success: false, message: 'An account with this email already exists.' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    const newId = await UserModel.create({
      name,
      email,
      phone,
      passwordHash,
      role,
      companyName,
      vehicleName,
    });

    await NotificationModel.create({
      userId: newId,
      title: 'Welcome to VoltNetwork!',
      message: 'Your account is ready. Explore charging stations near you.',
      type: 'system',
    });

    const user = await UserModel.findById(newId);
    delete user.password_hash;
    const token = signToken(user);

    res.status(201).json({
      success: true,
      message: 'Account created successfully.',
      token,
      token_type: 'Bearer',
      expires_in: '7d',
      data: user,
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.forgotPassword = async (req, res) => {
  try {
    const email = (req.body.email || '').trim();
    if (!email) {
      return res.status(400).json({ success: false, message: 'Email is required.' });
    }
    const user = await UserModel.findByEmail(email);
    if (!user) {
      return res.status(404).json({ success: false, message: 'No account found with this email.' });
    }

    const otpCode = String(Math.floor(1000 + Math.random() * 9000));
    await OtpModel.createOtp(email, otpCode);

    res.json({
      success: true,
      message: 'OTP sent successfully.',
      data: { email, otp_preview: otpCode, expires_in_minutes: 10 },
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.verifyOtp = async (req, res) => {
  try {
    const email = (req.body.email || '').trim();
    const otp = (req.body.otp || '').trim();
    if (!email || !otp) {
      return res.status(400).json({ success: false, message: 'Email and OTP are required.' });
    }

    const valid = await OtpModel.verifyOtp(email, otp);
    if (!valid) {
      return res.status(400).json({ success: false, message: 'Invalid or expired OTP.' });
    }

    res.json({ success: true, message: 'OTP verified successfully.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.resetPassword = async (req, res) => {
  try {
    const email = (req.body.email || '').trim();
    const newPassword = req.body.new_password || '';
    const otp = (req.body.otp || '').trim();
    if (!email || !newPassword) {
      return res.status(400).json({ success: false, message: 'Email and new password are required.' });
    }
    if (otp) {
      const verified = await OtpModel.isOtpVerified(email, otp);
      if (!verified) {
        return res.status(400).json({ success: false, message: 'OTP not verified or expired.' });
      }
    }
    const passwordHash = await bcrypt.hash(newPassword, 10);
    const affected = await UserModel.updatePasswordByEmail(email, passwordHash);
    if (affected === 0) {
      return res.status(404).json({ success: false, message: 'No user found with that email.' });
    }
    await OtpModel.clearByEmail(email);
    res.json({ success: true, message: 'Password updated successfully.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.me = async (req, res) => {
  try {
    const user = await UserModel.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }
    delete user.password_hash;
    res.json({ success: true, data: user });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getProfile = async (req, res) => {
  try {
    const user = await UserModel.findById(req.params.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }
    delete user.password_hash;
    res.json({ success: true, data: user });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.updateProfile = async (req, res) => {
  try {
    const userId = Number(req.params.id);
    const name = (req.body.name || '').trim();
    const phone = (req.body.phone || '').trim() || '+91 98765 43210';
    const vehicleName = (req.body.vehicle_name || '').trim() || 'Tesla Model 3 Long Range';
    const vehiclePlate = (req.body.vehicle_plate || '').trim() || 'EV-8492-CA';
    const companyName = (req.body.company_name || '').trim() || null;

    if (!userId || !name) {
      return res.status(400).json({ success: false, message: 'Valid user id and name are required.' });
    }

    const user = await UserModel.updateProfile(userId, {
      name,
      phone,
      vehicleName,
      vehiclePlate,
      companyName,
    });
    delete user.password_hash;
    res.json({ success: true, message: 'Profile updated.', data: user });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.verifyToken = async (req, res) => {
  try {
    const user = await UserModel.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User no longer exists.' });
    }
    delete user.password_hash;
    res.json({
      success: true,
      message: 'JWT token is valid.',
      data: { valid: true, user, token_payload: req.user },
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.refreshToken = async (req, res) => {
  try {
    let userId = req.user ? req.user.id : (req.body.user_id ? Number(req.body.user_id) : null);
    if (!userId && req.body.email) {
      const u = await UserModel.findByEmail(req.body.email);
      if (u) userId = u.id;
    }

    if (!userId) {
      return res.status(400).json({ success: false, message: 'Valid token, user_id, or email required.' });
    }

    const user = await UserModel.findById(userId);
    if (!user) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    delete user.password_hash;
    const token = signToken(user);
    res.json({
      success: true,
      message: 'Token generated successfully.',
      token,
      token_type: 'Bearer',
      expires_in: '7d',
      data: user,
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

