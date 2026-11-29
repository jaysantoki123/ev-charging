const pool = require('../config/db');

class ReviewModel {
  static async findAll({ stationId = null, ownerId = null }) {
    let sql = `SELECT r.*, u.name AS user_name, s.name AS station_name
               FROM reviews r
               JOIN users u ON r.user_id = u.id
               JOIN stations s ON r.station_id = s.id
               WHERE 1=1`;
    const params = [];
    if (stationId) {
      sql += ' AND r.station_id = ?';
      params.push(stationId);
    }
    if (ownerId) {
      sql += ' AND s.owner_id = ?';
      params.push(ownerId);
    }
    sql += ' ORDER BY r.created_at DESC';

    const [rows] = await pool.query(sql, params);
    return rows;
  }

  static async findByStation(stationId) {
    const [rows] = await pool.query(
      'SELECT r.*, u.name AS user_name FROM reviews r JOIN users u ON r.user_id = u.id WHERE r.station_id = ? ORDER BY r.created_at DESC',
      [stationId]
    );
    return rows;
  }

  static async create({ stationId, userId, rating, comment }) {
    const [result] = await pool.query(
      'INSERT INTO reviews (station_id, user_id, rating, comment) VALUES (?, ?, ?, ?)',
      [stationId, userId, rating, comment]
    );

    const [agg] = await pool.query(
      'SELECT AVG(rating) AS avg_rating, COUNT(*) AS cnt FROM reviews WHERE station_id = ?',
      [stationId]
    );
    await pool.query('UPDATE stations SET rating = ?, reviews_count = ? WHERE id = ?', [
      Number(Number(agg[0].avg_rating || 5).toFixed(2)),
      Number(agg[0].cnt || 1),
      stationId,
    ]);
    return result.insertId;
  }

  static async reply(id, ownerReply) {
    await pool.query('UPDATE reviews SET owner_reply = ?, reply_at = NOW() WHERE id = ?', [ownerReply, id]);
  }
}

module.exports = ReviewModel;
