const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// Get all task photos
router.get('/task-photos', async (req, res) => {
  try {
    const photos = await getRows('SELECT * FROM taskPhotos');
    res.status(200).json(photos);
  } catch (err) {
    res.status(500).json({ message: 'Error fetching task photos', error: err });
  }
});

// Add a task photo
router.post('/task-photos', async (req, res) => {
  const { bookingId, providerId, photoType, photoUrl } = req.body;

  try {
    const result = await runQuery(
      'INSERT INTO taskPhotos (bookingId, providerId, photoType, photoUrl) VALUES (?, ?, ?, ?)',
      [bookingId, providerId, photoType, photoUrl]
    );
    res.status(201).json({ id: result.id, bookingId, providerId, photoType, photoUrl });
  } catch (err) {
    res.status(500).json({ message: 'Error adding task photo', error: err });
  }
});

module.exports = router;
