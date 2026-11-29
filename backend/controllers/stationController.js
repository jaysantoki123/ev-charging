const StationModel = require('../models/stationModel');
const ChargerModel = require('../models/chargerModel');
const ReviewModel = require('../models/reviewModel');

exports.listStations = async (req, res) => {
  try {
    const stations = await StationModel.findAll({
      ownerId: req.query.owner_id ? Number(req.query.owner_id) : null,
      userId: Number(req.query.user_id || 0),
      category: req.query.category || null,
      search: (req.query.search || '').trim(),
    });
    res.json({ success: true, data: stations });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.getStationDetail = async (req, res) => {
  try {
    const id = Number(req.params.id);
    const station = await StationModel.findById(id);
    if (!station) {
      return res.status(404).json({ success: false, message: 'Station not found.' });
    }

    const [chargers, reviews] = await Promise.all([
      ChargerModel.findByStation(id),
      ReviewModel.findByStation(id),
    ]);
    station.chargers_list = chargers;
    station.reviews_list = reviews;

    res.json({ success: true, data: station });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.createStation = async (req, res) => {
  try {
    const ownerId = Number(req.body.owner_id || req.user?.id || 0);
    const name = (req.body.name || '').trim();
    const address = (req.body.address || '').trim();
    if (!ownerId || !name || !address) {
      return res.status(400).json({ success: false, message: 'owner_id, name, and address are required.' });
    }

    const newId = await StationModel.create({
      ownerId,
      name,
      address,
      lat: Number(req.body.latitude || 37.7749),
      lng: Number(req.body.longitude || -122.4194),
      price: Number(req.body.price_per_kwh || 18.0),
      category: (req.body.category || 'Fast Charging').trim(),
      typeBadge: (req.body.type_badge || 'DC Fast • CCS2').trim(),
      openHours: (req.body.open_hours || '24/7 Open').trim(),
      amenities: (req.body.amenities || 'WiFi, Restroom, Parking').trim(),
    });

    res.status(201).json({ success: true, message: 'Station created successfully.', data: { id: newId } });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.updateStation = async (req, res) => {
  try {
    const id = Number(req.params.id);
    const name = (req.body.name || '').trim();
    if (!id || !name) {
      return res.status(400).json({ success: false, message: 'Station id and name are required.' });
    }

    await StationModel.update(id, {
      name,
      address: (req.body.address || '').trim(),
      price: Number(req.body.price_per_kwh || 18.0),
      isOnline: req.body.is_online !== undefined ? Boolean(req.body.is_online) : true,
    });
    res.json({ success: true, message: 'Station updated.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.toggleFavorite = async (req, res) => {
  try {
    const userId = Number(req.body.user_id || req.user?.id || 0);
    const stationId = Number(req.body.station_id || 0);
    if (!userId || !stationId) {
      return res.status(400).json({ success: false, message: 'user_id and station_id are required.' });
    }

    const isFavorite = await StationModel.toggleFavorite(userId, stationId);
    res.json({
      success: true,
      message: isFavorite ? 'Added to favorites.' : 'Removed from favorites.',
      data: { is_favorite: isFavorite },
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
