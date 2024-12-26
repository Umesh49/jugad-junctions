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
    } else if (providerId) {
      query += ' WHERE b.providerId = ?';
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

// GET single booking with complete details
router.get('/bookings/:bookingId', async (req, res) => {
  const { bookingId } = req.params;
  const { userId } = req.query;

  try {
    if (!bookingId || !userId) {
      return res.status(400).json({
        message: 'Both bookingId and userId are required'
      });
    }

    const query = `
      SELECT
        b.bookingId, b.userId, b.providerId, b.serviceId, b.bookingDate, b.status,
        b.totalPrice, s.name AS serviceName, s.description AS serviceDescription,
        s.duration AS serviceDuration, s.price AS servicePrice,
        sp.name AS providerName, sp.phone AS providerPhone, sp.email AS providerEmail,
        sp.profileImage AS providerImage, sp.rating AS providerRating, sp.experience AS providerExperience,
        py.paymentId, py.paymentDate, py.amount AS paymentAmount, py.status AS paymentStatus, py.paymentMethod,
        strftime('%Y-%m-%dT%H:%M:%S', b.bookingDate) AS bookingDate,
        strftime('%Y-%m-%dT%H:%M:%S', b.createdAt) AS createdAt
      FROM bookings b
      LEFT JOIN services s ON b.serviceId = s.serviceId
      LEFT JOIN serviceProviders sp ON b.providerId = sp.providerId
      LEFT JOIN payments py ON b.bookingId = py.bookingId
      WHERE b.bookingId = ? AND b.userId = ?
    `;

    const booking = await getRows(query, [bookingId, userId]);

    if (!booking.length) {
      return res.status(404).json({
        message: 'Booking not found or unauthorized access'
      });
    }

    const bookingData = {
      bookingDetails: {
        bookingId: booking[0].bookingId,
        userId: booking[0].userId,
        status: booking[0].status,
        bookingDate: booking[0].bookingDate,
        createdAt: booking[0].createdAt,
        totalPrice: booking[0].totalPrice,
      },
      service: {
        serviceId: booking[0].serviceId,
        name: booking[0].serviceName,
        description: booking[0].serviceDescription,
        duration: booking[0].serviceDuration,
        price: booking[0].servicePrice,
      },
      provider: {
        providerId: booking[0].providerId,
        name: booking[0].providerName,
        phone: booking[0].providerPhone,
        email: booking[0].providerEmail,
        profileImage: booking[0].providerImage,
        rating: booking[0].providerRating,
        experience: booking[0].providerExperience,
      },
      payment: {
        paymentId: booking[0].paymentId,
        paymentDate: booking[0].paymentDate,
        amount: booking[0].paymentAmount,
        status: booking[0].paymentStatus,
        paymentMethod: booking[0].paymentMethod,
      }
    };

    res.status(200).json(bookingData);
  } catch (err) {
    console.error('Error fetching booking details:', err);
    res.status(500).json({
      message: 'Error fetching booking details',
      error: err.message
    });
  }
});

// GET payment details for a booking
router.get('/payments', async (req, res) => {
  const { bookingId, userId } = req.query;

  try {
    if (!bookingId || !userId) {
      return res.status(400).json({
        message: 'Both bookingId and userId are required'
      });
    }

    const query = `
      SELECT
        p.paymentId, p.paymentDate, p.amount AS paymentAmount, p.status AS paymentStatus,
        p.paymentMethod, strftime('%Y-%m-%dT%H:%M:%S', p.paymentDate) AS paymentDate
      FROM payments p
      JOIN bookings b ON p.bookingId = b.bookingId
      WHERE p.bookingId = ? AND p.userId = ?
    `;

    const payments = await getRows(query, [bookingId, userId]);

    if (!payments.length) {
      return res.status(404).json({
        message: 'Payment not found'
      });
    }

    res.status(200).json(payments[0]);
  } catch (err) {
    console.error('Error fetching payment details:', err);
    res.status(500).json({
      message: 'Error fetching payment details',
      error: err.message
    });
  }
});

// GET service provider details for a booking
router.get('/service_providers/booking/:bookingId', async (req, res) => {
  const { bookingId } = req.params;
  const { userId } = req.query;

  try {
    if (!bookingId || !userId) {
      return res.status(400).json({
        message: 'Both bookingId and userId are required'
      });
    }

    const query = `
      SELECT
        sp.providerId, sp.name AS providerName, sp.phone AS providerPhone, sp.email AS providerEmail,
        sp.profileImage AS providerImage, sp.rating AS providerRating, sp.experience AS providerExperience,
        COUNT(DISTINCT r.reviewId) AS reviewCount, AVG(r.rating) AS averageRating,
        strftime('%Y-%m-%dT%H:%M:%S', sp.createdAt) AS createdAt
      FROM serviceProviders sp
      JOIN bookings b ON sp.providerId = b.providerId
      LEFT JOIN reviews r ON sp.providerId = r.providerId
      WHERE b.bookingId = ? AND b.userId = ?
      GROUP BY sp.providerId
    `;

    const providers = await getRows(query, [bookingId, userId]);

    if (!providers.length) {
      return res.status(404).json({
        message: 'Service provider not found'
      });
    }

    // Add a speciality field in the response (static for now)
    const providerData = providers[0];
    providerData.speciality = providerData.speciality || "No speciality"; // Default value for speciality

    res.status(200).json(providerData);
  } catch (err) {
    console.error('Error fetching provider details:', err);
    res.status(500).json({
      message: 'Error fetching provider details',
      error: err.message
    });
  }
});

module.exports = router;
