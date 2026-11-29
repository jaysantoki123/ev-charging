const pool = require('../config/db');

class BookingModel {
  static async findAll({ userId = null, ownerId = null, status = null }) {
    let sql = `SELECT b.*,
               s.name AS station_name, s.address AS station_address, s.latitude, s.longitude,
               c.name AS charger_name, c.connector_type, c.power_kw,
               u.name AS driver_name, u.email AS driver_email
               FROM bookings b
               JOIN stations s ON b.station_id = s.id
               LEFT JOIN chargers c ON b.charger_id = c.id
               JOIN users u ON b.user_id = u.id
               WHERE 1=1`;
    const params = [];

    if (userId) {
      sql += ' AND b.user_id = ?';
      params.push(userId);
    }
    if (ownerId) {
      sql += ' AND s.owner_id = ?';
      params.push(ownerId);
    }
    if (status && status !== 'All' && status !== 'All Status') {
      if (status === 'Active') {
        sql += " AND b.status IN ('Active', 'Charging Now')";
      } else if (status === 'Checked') {
        sql += " AND b.status IN ('Completed', 'Charging Now', 'Active')";
      } else {
        sql += ' AND b.status = ?';
        params.push(status);
      }
    }

    sql += ' ORDER BY b.created_at DESC';
    const [rows] = await pool.query(sql, params);
    return rows;
  }

  static async findActiveForDriver(userId) {
    const [rows] = await pool.query(
      `SELECT b.*, s.name AS station_name, s.address AS station_address, s.latitude, s.longitude, c.name AS charger_name, c.power_kw
       FROM bookings b
       JOIN stations s ON b.station_id = s.id
       LEFT JOIN chargers c ON b.charger_id = c.id
       WHERE b.user_id = ? AND b.status IN ('Charging Now', 'Active', 'Upcoming')
       ORDER BY FIELD(b.status, 'Charging Now', 'Active', 'Upcoming'), b.booking_date ASC
       LIMIT 1`,
      [userId]
    );
    return rows[0] || null;
  }

  static async getOwnerMetrics(ownerId) {
    const [rows] = await pool.query(
      `SELECT COALESCE(SUM(b.estimated_cost), 0) AS total_revenue,
              COUNT(*) AS total_bookings,
              SUM(CASE WHEN b.status IN ('Charging Now', 'Active') THEN 1 ELSE 0 END) AS active_sessions
       FROM bookings b
       JOIN stations s ON b.station_id = s.id
       WHERE s.owner_id = ?`,
      [ownerId]
    );
    return rows[0] || { total_revenue: 0, total_bookings: 0, active_sessions: 0 };
  }

  static async findRecentForOwner(ownerId, limit = 5) {
    const [rows] = await pool.query(
      `SELECT b.*, u.name AS driver_name, s.name AS station_name, c.name AS charger_name
       FROM bookings b
       JOIN stations s ON b.station_id = s.id
       JOIN users u ON b.user_id = u.id
       LEFT JOIN chargers c ON b.charger_id = c.id
       WHERE s.owner_id = ?
       ORDER BY b.created_at DESC LIMIT ?`,
      [ownerId, limit]
    );
    return rows;
  }

  static async createWithPayment({
    code,
    userId,
    stationId,
    chargerId,
    vehicleInfo,
    bookingDate,
    timeSlot,
    duration,
    cost,
    paymentMethod,
    txnRef,
  }) {
    const [result] = await pool.query(
      `INSERT INTO bookings (booking_code, user_id, station_id, charger_id, vehicle_info, booking_date, time_slot, duration_minutes, status, estimated_cost, payment_method, payment_status)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'Upcoming', ?, ?, 'Paid')`,
      [code, userId, stationId, chargerId, vehicleInfo, bookingDate, timeSlot, duration, cost, paymentMethod]
    );
    const bookingId = result.insertId;

    await pool.query(
      `INSERT INTO payments (booking_id, user_id, amount, method, transaction_ref, status)
       VALUES (?, ?, ?, ?, ?, 'Paid')`,
      [bookingId, userId, cost, paymentMethod, txnRef]
    );
    return bookingId;
  }

  static async updateStatus(id, status) {
    await pool.query('UPDATE bookings SET status = ? WHERE id = ?', [status, id]);
    const [bRows] = await pool.query('SELECT charger_id FROM bookings WHERE id = ?', [id]);
    if (bRows[0]?.charger_id) {
      const chargerStatus = status === 'Charging Now' || status === 'Active' ? 'Charging' : 'Available';
      await pool.query('UPDATE chargers SET status = ? WHERE id = ?', [chargerStatus, bRows[0].charger_id]);
    }
  }
}

module.exports = BookingModel;
