const pool = require('../config/db');

class UserModel {
  static async findByEmail(email) {
    const [rows] = await pool.query('SELECT * FROM users WHERE email = ? LIMIT 1', [email]);
    return rows[0] || null;
  }

  static async findById(id) {
    const [rows] = await pool.query('SELECT * FROM users WHERE id = ? LIMIT 1', [id]);
    return rows[0] || null;
  }

  static async findPublicById(id) {
    const [rows] = await pool.query(
      'SELECT id, name, email, phone, role, company_name, vehicle_name, vehicle_plate, battery_percent, range_km, wallet_balance FROM users WHERE id = ? LIMIT 1',
      [id]
    );
    return rows[0] || null;
  }

  static async create({ name, email, phone, passwordHash, role, companyName, vehicleName }) {
    const [result] = await pool.query(
      `INSERT INTO users (name, email, phone, password_hash, role, company_name, vehicle_name)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [name, email, phone, passwordHash, role, companyName, vehicleName]
    );
    return result.insertId;
  }

  static async updatePasswordByEmail(email, passwordHash) {
    const [result] = await pool.query('UPDATE users SET password_hash = ? WHERE email = ?', [
      passwordHash,
      email,
    ]);
    return result.affectedRows;
  }

  static async updateProfile(id, { name, phone, vehicleName, vehiclePlate, companyName }) {
    await pool.query(
      'UPDATE users SET name = ?, phone = ?, vehicle_name = ?, vehicle_plate = ?, company_name = ? WHERE id = ?',
      [name, phone, vehicleName, vehiclePlate, companyName, id]
    );
    return this.findById(id);
  }
}

module.exports = UserModel;
