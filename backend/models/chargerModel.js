const pool = require('../config/db');

class ChargerModel {
  static async findAll({ stationId = null, ownerId = null }) {
    let sql = `SELECT c.*, s.name AS station_name, s.address AS station_address
               FROM chargers c
               JOIN stations s ON c.station_id = s.id
               WHERE 1=1`;
    const params = [];
    if (stationId) {
      sql += ' AND c.station_id = ?';
      params.push(stationId);
    }
    if (ownerId) {
      sql += ' AND s.owner_id = ?';
      params.push(ownerId);
    }
    sql += ' ORDER BY c.id ASC';

    const [rows] = await pool.query(sql, params);
    return rows;
  }

  static async findByStation(stationId) {
    const [rows] = await pool.query('SELECT * FROM chargers WHERE station_id = ? ORDER BY id ASC', [stationId]);
    return rows;
  }

  static async findFirstEnabledByStation(stationId) {
    const [rows] = await pool.query(
      'SELECT id FROM chargers WHERE station_id = ? AND is_enabled = 1 ORDER BY id ASC LIMIT 1',
      [stationId]
    );
    return rows[0]?.id || null;
  }

  static async getOwnerBayStats(ownerId) {
    const [rows] = await pool.query(
      `SELECT COUNT(*) AS total_bays,
              SUM(CASE WHEN c.status = 'Available' AND c.is_enabled = 1 THEN 1 ELSE 0 END) AS available_bays
       FROM chargers c
       JOIN stations s ON c.station_id = s.id
       WHERE s.owner_id = ?`,
      [ownerId]
    );
    return rows[0] || { total_bays: 0, available_bays: 0 };
  }

  static async findOwnerBays(ownerId, limit = 8) {
    const [rows] = await pool.query(
      `SELECT c.*, s.name AS station_name
       FROM chargers c
       JOIN stations s ON c.station_id = s.id
       WHERE s.owner_id = ?
       ORDER BY c.id ASC LIMIT ?`,
      [ownerId, limit]
    );
    return rows;
  }

  static async create({ stationId, name, connector, powerKw, price }) {
    const [result] = await pool.query(
      `INSERT INTO chargers (station_id, name, connector_type, power_kw, price_per_kwh, status, is_enabled)
       VALUES (?, ?, ?, ?, ?, 'Available', 1)`,
      [stationId, name, connector, powerKw, price]
    );
    return result.insertId;
  }

  static async update(id, { name, connector, powerKw, price }) {
    await pool.query(
      'UPDATE chargers SET name = ?, connector_type = ?, power_kw = ?, price_per_kwh = ? WHERE id = ?',
      [name, connector, powerKw, price, id]
    );
  }

  static async toggleStatus(id, { isEnabled, status, reason }) {
    await pool.query('UPDATE chargers SET is_enabled = ?, status = ?, disable_reason = ? WHERE id = ?', [
      isEnabled ? 1 : 0,
      status,
      reason,
      id,
    ]);
  }
}

module.exports = ChargerModel;
