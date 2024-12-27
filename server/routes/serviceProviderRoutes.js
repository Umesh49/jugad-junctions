const express = require('express');
const cors = require('cors'); // Add CORS
const { runQuery, getRows } = require('../database');
const router = express.Router();

router.use(cors()); // Allow cross-origin requests

// GET all service providers by serviceId with average rating and review count
router.get('/service_providers', async (req, res) => {
  const { serviceId } = req.query;

  if (isNaN(serviceId)) {
    return res.status(400).json({ message: 'Invalid serviceId' });
  }

  try {
    const providerQuery = `
      SELECT sp.providerId,
             sp.name,
             sp.phone,
             sp.email,
             sp.speciality,
             sp.profileImage,
             sp.price,
             sp.experience,
             sp.reviews,
             AVG(rr.rating) AS averageRating,
             COUNT(DISTINCT rr.reviewId) AS reviewCount,
             sp.createdAt
      FROM serviceProviders sp
      LEFT JOIN ratingReviews rr ON sp.providerId = rr.providerId
      WHERE sp.serviceId = ?
      GROUP BY sp.providerId, sp.name, sp.phone, sp.email, sp.speciality, sp.profileImage, sp.price, sp.experience, sp.reviews, sp.createdAt`;

    const providerRows = await getRows(providerQuery, [serviceId]);

    if (providerRows.length === 0) {
      return res.status(404).json({ message: 'No service providers found for this service' });
    }

    res.status(200).json(providerRows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Error fetching service providers', error: err.message });
  }
});

// Fetch all data related to the service provider
router.get('/service_providers/:providerId', async (req, res) => {
  const { providerId } = req.params;

  if (isNaN(providerId)) {
    return res.status(400).json({ message: 'Invalid providerId' });
  }

  try {
    // 1. Fetch provider details
    const providerQuery = `
      SELECT sp.providerId,
             sp.name,
             sp.phone,
             sp.email,
             sp.speciality,
             sp.profileImage,
             sp.price,
             sp.experience,
             sp.reviews,
             AVG(rr.rating) AS averageRating,
             COUNT(DISTINCT rr.reviewId) AS reviewCount,
             sp.createdAt
      FROM serviceProviders sp
      LEFT JOIN ratingReviews rr ON sp.providerId = rr.providerId
      WHERE sp.providerId = ?`;

    const [provider] = await getRows(providerQuery, [providerId]);

    if (!provider) {
      return res.status(404).json({ message: 'Service provider not found' });
    }

    // 2. Fetch recent reviews for the provider
    const reviewsQuery = `
      SELECT rr.rating,
             rr.reviewText,
             u.name as userName,
             rr.createdAt
      FROM ratingReviews rr
      JOIN users u ON rr.userId = u.userId
      WHERE rr.providerId = ?
      ORDER BY rr.createdAt DESC
      LIMIT 3`;

    const recentReviews = await getRows(reviewsQuery, [providerId]);

    // 3. Fetch recent works for the provider (completed photos)
    const photosQuery = `
      SELECT photoUrl, uploadedAt
      FROM taskPhotos
      WHERE providerId = ? AND photoType = 'completed'
      ORDER BY uploadedAt DESC
      LIMIT 6`;

    const recentWorks = await getRows(photosQuery, [providerId]);

    // 4. Fetch provider availability (schedule)
    const scheduleQuery = `
      SELECT availableDate, slots
      FROM schedules
      WHERE providerId = ?
      ORDER BY availableDate DESC`;

    const schedules = await getRows(scheduleQuery, [providerId]);

    // Format schedule data (convert slots string to array)
    const formattedSchedules = schedules.map(schedule => ({
      availableDate: schedule.availableDate,
      availableSlots: JSON.parse(schedule.slots).map((slot, index) => ({
        slotIndex: index,
        available: !slot // Assuming true means booked, so false means available
      }))
    }));

    // 5. Fetch provider bookings (details of past/current bookings)
    const bookingsQuery = `
      SELECT b.bookingId,
             b.userId,
             b.status,
             b.bookingDate,
             b.totalPrice
      FROM bookings b
      WHERE b.providerId = ?`;

    const bookings = await getRows(bookingsQuery, [providerId]);

    // 6. Fetch payments related to the provider
    const paymentsQuery = `
      SELECT p.paymentId,
             p.paymentDate,
             p.amount,
             p.status,
             p.paymentMethod
      FROM payments p
      WHERE p.providerId = ?`;

    const payments = await getRows(paymentsQuery, [providerId]);

    // Combine provider data with recent reviews, works, schedules, bookings, and payments
    const providerData = {
      ...provider,
      recentReviews,
      recentWorks,
      schedules: formattedSchedules,
      bookings,
      payments
    };

    res.status(200).json(providerData);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Error fetching service provider details', error: err.message });
  }
});

module.exports = router;
