const BookingModel = require('../models/bookingModel');
const ChargerModel = require('../models/chargerModel');
const StationModel = require('../models/stationModel');
const NotificationModel = require('../models/notificationModel');

exports.listBookings = async (req, res) => {
  try {
    const userId = req.query.user_id
        ? Number(req.query.user_id)
        : (req.user && req.user.role === 'driver' ? req.user.id : null);
    const ownerId = req.query.owner_id
        ? Number(req.query.owner_id)
        : (req.user && req.user.role === 'owner' ? req.user.id : null);

    const rows = await BookingModel.findAll({
      userId,
      ownerId,
      status: req.query.status || null,
    });
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.createBooking = async (req, res) => {
  try {
    const userId = Number(req.body.user_id || req.user?.id || 0);
    const stationId = Number(req.body.station_id || 0);
    if (!userId || !stationId) {
      return res.status(400).json({ success: false, message: 'user_id and station_id are required.' });
    }

    let chargerId = req.body.charger_id ? Number(req.body.charger_id) : null;
    if (!chargerId) {
      chargerId = await ChargerModel.findFirstEnabledByStation(stationId);
    }

    const bookingDate = req.body.booking_date || new Date().toISOString().slice(0, 10);
    const timeSlot = (req.body.time_slot || '08:30 AM').trim();
    const code = `VN-${new Date().getFullYear()}-${Math.floor(1000 + Math.random() * 9000)}`;
    const txnRef = `TXN-VN-${Math.floor(100000 + Math.random() * 900000)}`;

    const bookingId = await BookingModel.createWithPayment({
      code,
      userId,
      stationId,
      chargerId,
      vehicleInfo: (req.body.vehicle_info || 'Tesla Model 3').trim(),
      bookingDate,
      timeSlot,
      duration: Number(req.body.duration_minutes || 45),
      cost: Number(req.body.estimated_cost || 320.0),
      paymentMethod: (req.body.payment_method || 'UPI').trim(),
      txnRef,
    });

    const station = await StationModel.findById(stationId);
    const stationName = station ? station.name : 'Charging Station';

    await NotificationModel.create({
      userId,
      title: 'Booking Confirmed',
      message: `Slot reserved at ${stationName} on ${bookingDate} at ${timeSlot} (${code}).`,
      type: 'booking',
    });

    if (station?.owner_id) {
      await NotificationModel.create({
        userId: station.owner_id,
        title: 'New Slot Booked',
        message: `New booking ${code} at ${stationName} for ${bookingDate} ${timeSlot}.`,
        type: 'booking',
      });
    }

    res.status(201).json({
      success: true,
      message: 'Booking confirmed!',
      data: { id: bookingId, booking_code: code, transaction_ref: txnRef },
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.updateBookingStatus = async (req, res) => {
  try {
    const id = Number(req.params.id);
    const status = (req.body.status || '').trim();
    if (!id || !status) {
      return res.status(400).json({ success: false, message: 'Booking id and status are required.' });
    }

    await BookingModel.updateStatus(id, status);
    res.json({ success: true, message: 'Booking status updated.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
