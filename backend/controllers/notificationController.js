const NotificationModel = require('../models/notificationModel');

exports.listNotifications = async (req, res) => {
  try {
    const userId = Number(req.query.user_id || req.user?.id || 0);
    const rows = await NotificationModel.findByUser(userId);
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.markRead = async (req, res) => {
  try {
    await NotificationModel.markRead({
      notificationId: req.body.notification_id ? Number(req.body.notification_id) : null,
      userId: req.body.user_id ? Number(req.body.user_id) : (req.user?.id || null),
    });
    res.json({ success: true, message: 'Notifications marked as read.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
