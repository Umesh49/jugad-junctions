const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// GET all ratings and reviews
router.get('/ratingReviews', async (req, res) => {
  try {
    const reviews = await getRows('SELECT * FROM ratingReviews');
    res.status(200).json(reviews);
  } catch (err) {
    res.status(500).json({ message: 'Error fetching reviews', error: err });
  }
});

// POST a new rating and review
router.post('/ratingReviews', async (req, res) => {
  const { bookingId, providerId, userId, rating, reviewText } = req.body;
  try {
    const result = await runQuery(
      'INSERT INTO ratingReviews (bookingId, providerId, userId, rating, reviewText) VALUES (?, ?, ?, ?, ?)',
      [bookingId, providerId, userId, rating, reviewText]
    );
    res.status(201).json({ id: result.id, bookingId, providerId, userId, rating, reviewText });
  } catch (err) {
    res.status(500).json({ message: 'Error adding review', error: err });
  }
});

module.exports = router;
