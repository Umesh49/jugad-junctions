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
             sp.price,
             sp.experience,
             AVG(rr.rating) AS averageRating,
             COUNT(DISTINCT rr.reviewId) AS reviewCount,
             sp.createdAt
      FROM serviceProviders sp
      LEFT JOIN ratingReviews rr ON sp.providerId = rr.providerId
      WHERE sp.serviceId = ?
      GROUP BY sp.providerId, sp.name, sp.price, sp.experience, sp.createdAt`;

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

// GET service provider details by providerId including recent reviews and works
router.get('/service_providers/:providerId', async (req, res) => {
  const { providerId } = req.params;

  if (isNaN(providerId)) {
    return res.status(400).json({ message: 'Invalid providerId' });
  }

  try {
    const providerQuery = `
      SELECT sp.providerId,
             sp.name,
             sp.phone,
             sp.email,
             sp.profileImage,
             AVG(rr.rating) AS averageRating,
             sp.price,
             sp.experience,
             COUNT(DISTINCT rr.reviewId) AS reviewCount,
             sp.serviceId,
             sp.createdAt
      FROM serviceProviders sp
      LEFT JOIN ratingReviews rr ON sp.providerId = rr.providerId
      WHERE sp.providerId = ?
      GROUP BY sp.providerId, sp.name, sp.phone, sp.email, sp.profileImage, sp.price, sp.experience, sp.serviceId, sp.createdAt`;

    const [provider] = await getRows(providerQuery, [providerId]);

    if (!provider) {
      return res.status(404).json({ message: 'Service provider not found' });
    }

    // Fetch recent reviews for the provider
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

    // Fetch recent works for the provider
    const photosQuery = `
      SELECT photoUrl, uploadedAt
      FROM taskPhotos
      WHERE providerId = ? AND photoType = 'completed'
      ORDER BY uploadedAt DESC
      LIMIT 6`;

    const recentWorks = await getRows(photosQuery, [providerId]);

    // Combine provider data with recent reviews and works
    const providerData = {
      ...provider,
      recentReviews,
      recentWorks
    };

    res.status(200).json(providerData);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Error fetching service provider details', error: err.message });
  }
});

module.exports = router;
