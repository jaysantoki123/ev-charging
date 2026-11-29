const pool = require('../config/db');

class OtpModel {
  static async createOtp(email, otpCode) {
    // Invalidate previous unverified OTPs for this email
    await pool.query('DELETE FROM password_otps WHERE email = ?', [email]);
    await pool.query(
      'INSERT INTO password_otps (email, otp_code, expires_at, is_verified) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 10 MINUTE), 0)',
      [email, otpCode]
    );
  }

  static async verifyOtp(email, otpCode) {
    const [rows] = await pool.query(
      `SELECT * FROM password_otps
       WHERE email = ? AND otp_code = ? AND expires_at >= NOW()
       ORDER BY id DESC LIMIT 1`,
      [email, otpCode]
    );
    const row = rows[0];
    if (!row) return false;

    await pool.query('UPDATE password_otps SET is_verified = 1 WHERE id = ?', [row.id]);
    return true;
  }

  static async isOtpVerified(email, otpCode) {
    const [rows] = await pool.query(
      `SELECT id FROM password_otps
       WHERE email = ? AND otp_code = ? AND is_verified = 1 AND expires_at >= NOW()
       ORDER BY id DESC LIMIT 1`,
      [email, otpCode]
    );
    return rows.length > 0;
  }

  static async clearByEmail(email) {
    await pool.query('DELETE FROM password_otps WHERE email = ?', [email]);
  }
}

module.exports = OtpModel;
