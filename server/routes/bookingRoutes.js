const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

router.get('/bookings/:bookingId', async (req, res) => {
  const { bookingId } = req.params;

  try {
    const query = `
      SELECT b.bookingId, b.userId, b.providerId, b.serviceId, b.bookingDate, b.status,
             b.totalPrice, b.time, b.addressId, b.scheduleId,
             s.name AS serviceName, sp.name AS providerName,
             strftime('%Y-%m-%dT%H:%M:%S', b.bookingDate) AS bookingDate
      FROM bookings b
      LEFT JOIN services s ON b.serviceId = s.serviceId
      LEFT JOIN serviceProviders sp ON b.providerId = sp.providerId
      WHERE b.bookingId = ?
    `;

    const [booking] = await getRows(query, [bookingId]);

    if (!booking) {
      return res.status(404).json({ message: 'Booking not found' });
    }

    res.status(200).json(booking);
  } catch (err) {
    console.error('Error fetching booking:', err);
    res.status(500).json({
      message: 'Error fetching booking',
      error: err.message
    });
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

    // First, insert the booking
    const insertQuery = `
      INSERT INTO bookings (
        userId, providerId, serviceId, bookingDate, totalPrice, status,
        time, addressId, scheduleId, createdAt
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))`;

    await runQuery(insertQuery, [
      userId, providerId, serviceId, bookingDate, totalPrice, status,
      time, addressId, scheduleId
    ]);

    // Immediately get the last inserted ID
    const [lastIdResult] = await getRows('SELECT last_insert_rowid() as bookingId');
    const bookingId = lastIdResult.bookingId;

    // Fetch the complete booking record
    const [newBooking] = await getRows(
      'SELECT * FROM bookings WHERE bookingId = ?',
      [bookingId]
    );

    if (!newBooking) {
      throw new Error('Failed to retrieve created booking');
    }

    // Log the created booking with the ID
    console.log('New booking created:', { bookingId, ...newBooking });

    // Return the complete booking data including the ID
    res.status(201).json({
      bookingId,
      ...newBooking
    });

  } catch (err) {
    console.error('Error creating booking:', err);
    res.status(500).json({
      message: 'Error creating booking',
      error: err.message
    });
  }
});

// GET all payments for a specific user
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

// PATCH update booking status to cancelled
router.patch('/bookings/:bookingId/cancel', async (req, res) => {
  const { bookingId } = req.params;

  try {
    // Check if the booking exists
    const [booking] = await getRows('SELECT * FROM bookings WHERE bookingId = ?', [bookingId]);

    if (!booking) {
      return res.status(404).json({ message: 'Booking not found' });
    }

    // Update the status to 'cancelled'
    const updateQuery = `
      UPDATE bookings
      SET status = 'cancelled'
      WHERE bookingId = ?
    `;

    const result = await runQuery(updateQuery, [bookingId]);

    // Check if the update was successful
    if (result.affectedRows === 0) {
      return res.status(400).json({ message: 'Failed to cancel booking' });
    }

    // Return the updated booking details
    const [updatedBooking] = await getRows(
      'SELECT * FROM bookings WHERE bookingId = ?',
      [bookingId]
    );

    res.status(200).json({
      message: 'Booking status updated to cancelled',
      booking: updatedBooking,
    });
  } catch (err) {
    console.error('Error cancelling booking:', err);
    res.status(500).json({
      message: 'Error cancelling booking',
      error: err.message,
    });
  }
});

module.exports = router;