const express = require('express');
const { getRows } = require('../database');
const router = express.Router();

const validateId = (id, res, type) => {
  if (!id || isNaN(id)) {
    res.status(400).json({ message: `${type} ID is invalid` });
    return false;
  }
  return true;
};

const handleDatabaseError = (err, res, message) => {
  console.error(err);
  res.status(500).json({ message });
};

// Refactored to return parsed features in a consistent format
const parseFeatures = (features) => {
  try {
    return Array.isArray(features) ? features : JSON.parse(features) || [];
  } catch (err) {
    return [];
  }
};
const getServiceRating = async (serviceId) => {
  try {
    // Updated query to calculate average rating from serviceProviders
    const query = `
      SELECT AVG(CASE WHEN rating IS NOT NULL THEN rating ELSE 0 END) as averageRating
      FROM serviceProviders
      WHERE serviceId = ?`;

    const result = await getRows(query, [serviceId]);

    // Log the raw result to see what we get
    console.log('Rating query result:', result);

    // If result is empty, return 0.0
    const averageRating = result[0]?.averageRating || 0;
    console.log('Calculated averageRating:', averageRating);

    return parseFloat(averageRating.toFixed(2)); // Ensures 2 decimal precision
  } catch (err) {
    console.error('Error calculating service rating:', err);
    return 0;
  }
};

// Reusable function to fetch and format service details with ratings
const getFormattedServices = async (query, params = []) => {
  try {
    const services = await getRows(query, params);

    // Calculate ratings for all services
    return await Promise.all(services.map(async (service) => {
      service.features = parseFeatures(service.features);
      service.averageRating = await getServiceRating(service.serviceId);
      return service;
    }));
  } catch (err) {
    throw new Error('Error fetching and formatting services');
  }
};

// Endpoint to fetch service details by serviceId
router.get('/services/:serviceId', async (req, res) => {
  const { serviceId } = req.params;
  if (!validateId(serviceId, res, 'Service')) return;

  try {
    const serviceRows = await getRows('SELECT * FROM services WHERE serviceId = ?', [serviceId]);
    if (!serviceRows.length) {
      return res.status(404).json({ message: 'Service not found' });
    }

    const service = serviceRows[0];
    service.features = parseFeatures(service.features);
    service.averageRating = await getServiceRating(serviceId);

    res.status(200).json({ data: service });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching service details');
  }
});

// Endpoint to fetch popular services
router.get('/popular-services', async (req, res) => {
  const limit = parseInt(req.query.limit) || 10;
  try {
    const query = `
      SELECT services.*, COUNT(bookings.serviceId) AS bookingCount
      FROM services
      LEFT JOIN bookings ON services.serviceId = bookings.serviceId
      GROUP BY services.serviceId
      ORDER BY bookingCount DESC
      LIMIT ?`;

    const popularServices = await getFormattedServices(query, [limit]);
    res.status(200).json({ data: popularServices });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching popular services');
  }
});

// Endpoint to fetch all services
router.get('/services', async (req, res) => {
  try {
    const services = await getFormattedServices('SELECT * FROM services');
    res.status(200).json({ data: services });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching services');
  }
});

// Endpoint to fetch past services for a specific user
router.get('/past-services/:userId', async (req, res) => {
  const { userId } = req.params;
  if (!validateId(userId, res, 'User')) return;

  try {
    const query = `
      SELECT services.*, bookings.bookingDate
      FROM services
      JOIN bookings ON services.serviceId = bookings.serviceId
      WHERE bookings.userId = ?
      ORDER BY bookings.bookingDate DESC`;

    const pastServices = await getFormattedServices(query, [userId]);

    if (pastServices.length === 0) {
      return res.status(200).json({ message: 'No past services booked' });
    }

    res.status(200).json({ data: pastServices });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching past services');
  }
});

module.exports = router;
