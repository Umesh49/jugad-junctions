const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// Get all task photos for a specific bookingId
router.get('/task-photos', async (req, res) => {
  const { bookingId } = req.query;  // Extract bookingId from the query parameters

  if (!bookingId) {
    return res.status(400).json({ message: 'bookingId is required' });
  }

  try {
    // Fetch task photos based on the bookingId
    const photos = await getRows('SELECT * FROM taskPhotos WHERE bookingId = ?', [bookingId]);
    if (photos.length === 0) {
      return res.status(200).json([]);  // If no photos found, return an empty array
    }
    res.status(200).json(photos);  // Send the task photos in response
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Error fetching task photos', error: err.message });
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
