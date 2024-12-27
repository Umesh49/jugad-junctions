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

const parseFeatures = (features) => {
  try {
    return JSON.parse(features);
  } catch (err) {
    return [];
  }
};


const getServiceRating = (rating) => {
  return rating != null ? parseFloat(rating.toFixed(2)) : 0;
};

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
    service.averageRating = getServiceRating(service.rating);

    res.status(200).json({ data: service });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching service details');
  }
});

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
    const popularServices = await getRows(query, [limit]);
    const formattedServices = popularServices.map((service) => {
      service.features = parseFeatures(service.features);
      service.averageRating = getServiceRating(service.rating);
      return service;
    });

    res.status(200).json({ data: formattedServices });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching popular services');
  }
});

router.get('/services', async (req, res) => {
  try {
    const services = await getRows('SELECT * FROM services');
    const formattedServices = services.map((service) => {
      service.features = parseFeatures(service.features);
      // Safely calculate the average rating (use 0 if rating is null)
      service.averageRating = getServiceRating(service.rating);
      return service;
    });

    res.status(200).json({ data: formattedServices });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching services');
  }
});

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
    const popularServices = await getRows(query, [limit]);
    const formattedServices = popularServices.map((service) => {
      service.features = parseFeatures(service.features);
      // Safely calculate the average rating (use 0 if rating is null)
      service.averageRating = getServiceRating(service.rating);
      return service;
    });

    res.status(200).json({ data: formattedServices });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching popular services');
  }
});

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
    const pastServices = await getRows(query, [userId]);
    if (pastServices.length === 0) {
      return res.status(200).json({ message: 'No past services booked' });
    }

    const formattedPastServices = pastServices.map((service) => {
      service.features = parseFeatures(service.features);
      // Safely calculate the average rating (use 0 if rating is null)
      service.averageRating = getServiceRating(service.rating);
      return service;
    });

    res.status(200).json({ data: formattedPastServices });
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching past services');
  }
});

module.exports = router;
