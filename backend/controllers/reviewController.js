const ReviewModel = require('../models/reviewModel');

exports.listReviews = async (req, res) => {
  try {
    const rows = await ReviewModel.findAll({
      stationId: req.query.station_id ? Number(req.query.station_id) : null,
      ownerId: req.query.owner_id ? Number(req.query.owner_id) : null,
    });
    res.json({ success: true, data: rows });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.createReview = async (req, res) => {
  try {
    const stationId = Number(req.body.station_id || 0);
    const userId = Number(req.body.user_id || req.user?.id || 0);
    const rating = Math.max(1, Math.min(5, Number(req.body.rating || 5)));
    const comment = (req.body.comment || '').trim();

    if (!stationId || !userId || !comment) {
      return res.status(400).json({ success: false, message: 'station_id, user_id, and comment are required.' });
    }

    const id = await ReviewModel.create({ stationId, userId, rating, comment });
    res.status(201).json({ success: true, message: 'Review submitted!', data: { id } });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};

exports.replyToReview = async (req, res) => {
  try {
    const id = Number(req.params.id);
    const reply = (req.body.owner_reply || '').trim();
    if (!id || !reply) {
      return res.status(400).json({ success: false, message: 'review id and owner_reply are required.' });
    }

    await ReviewModel.reply(id, reply);
    res.json({ success: true, message: 'Reply posted.' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
};
