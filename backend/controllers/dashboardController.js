const UserModel = require('../models/userModel');
const BookingModel = require('../models/bookingModel');
const StationModel = require('../models/stationModel');
const ChargerModel = require('../models/chargerModel');
const NotificationModel = require('../models/notificationModel');

exports.getDashboard = async (req, res) => {
  try {
    const role = req.query.role || req.user?.role || 'driver';
    const userId = Number(req.query.user_id || req.user?.id || 1);

    if (role === 'driver') {
      const [user, activeBooking, nearbyStations, unreadNotifications] = await Promise.all([
        UserModel.findPublicById(userId),
        BookingModel.findActiveForDriver(userId),
        StationModel.findNearbyTop(5),
        NotificationModel.countUnread(userId),
      ]);

      return res.json({
        success: true,
        data: {
          user,
          active_booking: activeBooking,
          nearby_stations: nearbyStations,
          unread_notifications: unreadNotifications,
        },
      });
    }

    if (role === 'owner') {
      const [owner, metrics, bays, recentBookings, chargerBays, unreadNotifications] = await Promise.all([
        UserModel.findPublicById(userId),
        BookingModel.getOwnerMetrics(userId),
        ChargerModel.getOwnerBayStats(userId),
        BookingModel.findRecentForOwner(userId, 5),
        ChargerModel.findOwnerBays(userId, 8),
        NotificationModel.countUnread(userId),
      ]);

      return res.json({
        success: true,
        data: {
          owner,
          metrics: {
            total_revenue: Number(metrics.total_revenue || 0),
            total_bookings: Number(metrics.total_bookings || 0),
            active_sessions: Number(metrics.active_sessions || 0),
            available_bays: Number(bays.available_bays || 0),
            total_bays: Number(bays.total_bays || 0),
          },
          recent_bookings: recentBookings,
          charger_bays: chargerBays,
          unread_notifications: unreadNotifications,
        },
      });
    }

    res.status(400).json({ success: false, message: 'Invalid role.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
