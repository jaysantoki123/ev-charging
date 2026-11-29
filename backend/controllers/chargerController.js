const ChargerModel = require('../models/chargerModel');

exports.listChargers = async (req, res) => {
  try {
    const rows = await ChargerModel.findAll({
      stationId: req.query.station_id ? Number(req.query.station_id) : null,
      ownerId: req.query.owner_id ? Number(req.query.owner_id) : null,
    });
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.createCharger = async (req, res) => {
  try {
    const stationId = Number(req.body.station_id || 0);
    const name = (req.body.name || '').trim();
    if (!stationId || !name) {
      return res.status(400).json({ success: false, message: 'station_id and name are required.' });
    }

    const id = await ChargerModel.create({
      stationId,
      name,
      connector: (req.body.connector_type || 'CCS2').trim(),
      powerKw: Number(req.body.power_kw || 120),
      price: Number(req.body.price_per_kwh || 18.0),
    });
    res.status(201).json({ success: true, message: 'Charger added.', data: { id } });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.updateCharger = async (req, res) => {
  try {
    const id = Number(req.params.id);
    const name = (req.body.name || '').trim();
    if (!id || !name) {
      return res.status(400).json({ success: false, message: 'Charger id and name are required.' });
    }

    await ChargerModel.update(id, {
      name,
      connector: (req.body.connector_type || 'CCS2').trim(),
      powerKw: Number(req.body.power_kw || 120),
      price: Number(req.body.price_per_kwh || 18.0),
    });
    res.json({ success: true, message: 'Charger updated.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.toggleChargerStatus = async (req, res) => {
  try {
    const id = Number(req.params.id);
    const isEnabled = Boolean(req.body.is_enabled);
    const status = (req.body.status || (isEnabled ? 'Available' : 'Disabled')).trim();
    const reason = (req.body.disable_reason || '').trim() || null;

    await ChargerModel.toggleStatus(id, { isEnabled, status, reason });
    res.json({ success: true, message: 'Charger status updated.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
