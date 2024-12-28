const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// GET all ratings and reviews
// GET if a booking has already been rated
router.get('/ratingReviews', async (req, res) => {
  const { bookingId } = req.query;

  if (!bookingId) {
    return res.status(400).json({ message: 'bookingId is required.' });
  }

  try {
    const ratings = await getRows(
      'SELECT * FROM ratingReviews WHERE bookingId = ?',
      [bookingId]
    );

    res.status(200).json(ratings); // Empty array if no rating exists
  } catch (err) {
    res.status(500).json({ message: 'Error checking ratings', error: err });
  }
});

// GET if a booking has already been rated
router.get('/ratings', async (req, res) => {
  const { bookingId } = req.query;

  if (!bookingId) {
    return res.status(400).json({ message: 'bookingId is required.' });
  }

  try {
    // Query to check if the bookingId has a rating
    const ratings = await getRows(
      'SELECT * FROM ratingReviews WHERE bookingId = ?',
      [bookingId]
    );

    if (ratings.length > 0) {
      res.status(200).json({ exists: true, rating: ratings[0] });
    } else {
      res.status(200).json({ exists: false });
    }
  } catch (err) {
    res.status(500).json({ message: 'Error checking ratings', error: err });
  }
});

// POST a new rating and review
router.post('/ratingReviews', async (req, res) => {
  const { bookingId, providerId, userId, rating, reviewText } = req.body;

  try {
    // Check if a rating already exists for this booking
    const existingRating = await getRows(
      'SELECT * FROM ratingReviews WHERE bookingId = ?',
      [bookingId]
    );

    if (existingRating.length > 0) {
      return res.status(409).json({ message: 'Rating already exists for this booking.' });
    }

    // Insert the new rating
    const result = await runQuery(
      `INSERT INTO ratingReviews (bookingId, providerId, userId, rating, reviewText)
       VALUES (?, ?, ?, ?, ?)`,
      [bookingId, providerId, userId, rating, reviewText]
    );

    res.status(201).json({
      id: result.insertId,
      bookingId,
      providerId,
      userId,
      rating,
      reviewText,
    });
  } catch (err) {
    res.status(500).json({ message: 'Error adding review', error: err });
  }
});

module.exports = router;
