const pool = require('../config/db');

class NotificationModel {
  static async findByUser(userId) {
    const [rows] = await pool.query(
      'SELECT * FROM notifications WHERE user_id = ? ORDER BY created_at DESC',
      [userId]
    );
    return rows;
  }

  static async countUnread(userId) {
    const [rows] = await pool.query(
      'SELECT COUNT(*) AS cnt FROM notifications WHERE user_id = ? AND is_read = 0',
      [userId]
    );
    return Number(rows[0]?.cnt || 0);
  }

  static async create({ userId, title, message, type = 'system' }) {
    await pool.query(
      'INSERT INTO notifications (user_id, title, message, type) VALUES (?, ?, ?, ?)',
      [userId, title, message, type]
    );
  }

  static async markRead({ notificationId = null, userId = null }) {
    if (notificationId) {
      await pool.query('UPDATE notifications SET is_read = 1 WHERE id = ?', [notificationId]);
    } else if (userId) {
      await pool.query('UPDATE notifications SET is_read = 1 WHERE user_id = ?', [userId]);
    }
  }
}

module.exports = NotificationModel;
