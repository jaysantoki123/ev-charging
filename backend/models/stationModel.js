const pool = require('../config/db');

class StationModel {
  static async findAll({ ownerId = null, userId = 0, category = null, search = '' }) {
    let sql = `SELECT s.*,
               (SELECT COUNT(*) FROM chargers c WHERE c.station_id = s.id) AS total_chargers,
               (SELECT COUNT(*) FROM chargers c WHERE c.station_id = s.id AND c.status = 'Available' AND c.is_enabled = 1) AS available_chargers,
               (SELECT COUNT(*) FROM bookings b WHERE b.station_id = s.id AND DATE(b.booking_date) = CURDATE()) AS sessions_today,
               (SELECT COALESCE(SUM(b.estimated_cost), 0) FROM bookings b WHERE b.station_id = s.id AND b.payment_status = 'Paid') AS total_revenue,
               EXISTS(SELECT 1 FROM favorites f WHERE f.station_id = s.id AND f.user_id = ?) AS is_favorite
               FROM stations s WHERE 1=1`;
    const params = [userId];

    if (ownerId) {
      sql += ' AND s.owner_id = ?';
      params.push(ownerId);
    }
    if (category && category !== 'All') {
      if (category === 'Available') {
        sql += ' AND s.is_online = 1';
      } else {
        sql += ' AND s.category = ?';
        params.push(category);
      }
    }
    if (search) {
      sql += ' AND (s.name LIKE ? OR s.address LIKE ?)';
      params.push(`%${search}%`, `%${search}%`);
    }

    sql += ' ORDER BY s.id ASC';
    const [rows] = await pool.query(sql, params);
    return rows;
  }

  static async findNearbyTop(limit = 5) {
    const [rows] = await pool.query(
      `SELECT s.*,
              (SELECT COUNT(*) FROM chargers c WHERE c.station_id = s.id) AS total_chargers,
              (SELECT COUNT(*) FROM chargers c WHERE c.station_id = s.id AND c.status = 'Available' AND c.is_enabled = 1) AS available_chargers
       FROM stations s WHERE s.is_online = 1 ORDER BY s.rating DESC LIMIT ?`,
      [limit]
    );
    return rows;
  }

  static async findById(id) {
    const [rows] = await pool.query('SELECT * FROM stations WHERE id = ? LIMIT 1', [id]);
    return rows[0] || null;
  }

  static async create({ ownerId, name, address, lat, lng, price, category, typeBadge, openHours, amenities }) {
    const [result] = await pool.query(
      `INSERT INTO stations (owner_id, name, address, latitude, longitude, price_per_kwh, status, is_online, category, type_badge, open_hours, amenities)
       VALUES (?, ?, ?, ?, ?, ?, 'Online', 1, ?, ?, ?, ?)`,
      [ownerId, name, address, lat, lng, price, category, typeBadge, openHours, amenities]
    );
    const newId = result.insertId;

    await pool.query(
      'INSERT INTO chargers (station_id, name, connector_type, power_kw, price_per_kwh, status) VALUES (?, ?, ?, ?, ?, "Available")',
      [newId, 'Bay 01 • Fast Charger', 'CCS2', 120, price]
    );
    return newId;
  }

  static async update(id, { name, address, price, isOnline }) {
    const status = isOnline ? 'Online' : 'Offline';
    await pool.query(
      'UPDATE stations SET name = ?, address = ?, price_per_kwh = ?, is_online = ?, status = ? WHERE id = ?',
      [name, address, price, isOnline ? 1 : 0, status, id]
    );
  }

  static async toggleFavorite(userId, stationId) {
    const [existing] = await pool.query(
      'SELECT id FROM favorites WHERE user_id = ? AND station_id = ?',
      [userId, stationId]
    );
    if (existing.length > 0) {
      await pool.query('DELETE FROM favorites WHERE id = ?', [existing[0].id]);
      return false;
    }
    await pool.query('INSERT INTO favorites (user_id, station_id) VALUES (?, ?)', [userId, stationId]);
    return true;
  }
}

module.exports = StationModel;
