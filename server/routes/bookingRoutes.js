const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// GET bookings by userId or providerId
router.get('/bookings', async (req, res) => {
  const { userId, providerId } = req.query;

  try {
    if (!userId && !providerId) {
      return res.status(400).json({ message: 'userId or providerId is required' });
    }

    let query = `
      SELECT b.bookingId, b.userId, b.providerId, b.serviceId, b.bookingDate, b.status,
             b.totalPrice, s.name AS serviceName, sp.name AS providerName,
             strftime('%Y-%m-%dT%H:%M:%S', b.bookingDate) AS bookingDate
      FROM bookings b
      LEFT JOIN services s ON b.serviceId = s.serviceId
      LEFT JOIN serviceProviders sp ON b.providerId = sp.providerId
    `;
    const params = [];

    if (userId) {
      query += ' WHERE b.userId = ?';
      params.push(userId);
    }
    if (providerId) {
      query += userId ? ' AND b.providerId = ?' : ' WHERE b.providerId = ?';
      params.push(providerId);
    }

    const bookings = await getRows(query, params);

    if (!bookings.length) {
      return res.status(404).json({ message: 'No bookings found' });
    }

    res.status(200).json(bookings);
  } catch (err) {
    console.error('Error fetching bookings:', err);
    res.status(500).json({ message: 'Error fetching bookings', error: err });
  }
});

// POST create a new booking
router.post('/bookings', async (req, res) => {
  const { userId, providerId, serviceId, bookingDate, totalPrice, status, time, addressId, scheduleId } = req.body;

  try {
    // Validate required fields
    const requiredFields = { userId, providerId, serviceId, bookingDate, totalPrice, status };
    const missingFields = Object.entries(requiredFields)
      .filter(([_, value]) => value == null)
      .map(([key]) => key);

    if (missingFields.length > 0) {
      return res.status(400).json({
        message: 'Required fields missing',
        missingFields
      });
    }

    // Additional validation for totalPrice
    if (totalPrice <= 0) {
      return res.status(400).json({ message: 'Invalid total price' });
    }

    const result = await runQuery(
      `INSERT INTO bookings (
        userId, providerId, serviceId, bookingDate, totalPrice, status,
        time, addressId, scheduleId, createdAt
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))`,
      [userId, providerId, serviceId, bookingDate, totalPrice, status, time, addressId, scheduleId]
    );

    const newBooking = {
      bookingId: result.insertId,
      userId,
      providerId,
      serviceId,
      bookingDate,
      totalPrice,
      status,
      time,
      addressId,
      scheduleId,
      createdAt: new Date().toISOString()
    };

    console.log('New booking created:', newBooking);

    res.status(201).json(newBooking);
  } catch (err) {
    console.error('Error creating booking:', err);
    res.status(500).json({
      message: 'Error creating booking',
      error: err.message
    });
  }
});

module.exports = router;
