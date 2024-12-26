const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// Helper function to parse features
const parseFeatures = (features) => JSON.parse(features || '[]');

// Helper function to handle database query errors
const handleDatabaseError = (err, res, message) => {
  console.error(err);
  res.status(500).json({ message, error: err.message });
};

// Helper function for validating numerical IDs
const validateId = (id, res, type) => {
  if (isNaN(id)) {
    return res.status(400).json({ message: `${type} ID must be a number` });
  }
  return true;
};

// Helper function to build the query result with features
const formatServiceResults = (services) => {
  return services.map(service => {
    service.features = parseFeatures(service.features);
    return service;
  });
};

// Helper function for validating required fields
const validateServiceFields = (fields, res) => {
  const { name, description, price, duration } = fields;
  if (!name || !description || !price || !duration) {
    return res.status(400).json({ message: 'Missing required fields: name, description, price, duration' });
  }
  return true;
};

// GET details for a single service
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

    res.status(200).json(service);
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching service details');
  }
});

// GET all services
router.get('/services', async (req, res) => {
  try {
    const services = await getRows('SELECT * FROM services');
    res.status(200).json(formatServiceResults(services));
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching services');
  }
});

// POST a new service
router.post('/services', async (req, res) => {
  const { name, description, price, imageUrl, duration, categoryId, features } = req.body;

  if (!categoryId || isNaN(categoryId)) {
    return res.status(400).json({ message: 'Invalid or missing categoryId' });
  }

  if (!validateServiceFields(req.body, res)) return;

  try {
    const featuresJson = JSON.stringify(features || []);
    const result = await runQuery(
      'INSERT INTO services (name, description, price, imageUrl, duration, categoryId, features) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [name, description, price, imageUrl, duration, categoryId, featuresJson]
    );

    res.status(201).json({ message: 'Service created successfully', serviceId: result.id });
  } catch (err) {
    handleDatabaseError(err, res, 'Error creating new service');
  }
});

// UPDATE a service
router.put('/services/:serviceId', async (req, res) => {
  const { serviceId } = req.params;
  const { name, description, price, imageUrl, duration, categoryId, features } = req.body;

  if (!validateId(serviceId, res, 'Service') || !validateId(categoryId, res, 'Category')) return;

  if (!validateServiceFields(req.body, res)) return;

  try {
    const featuresJson = JSON.stringify(features || []);
    await runQuery(
      'UPDATE services SET name = ?, description = ?, price = ?, imageUrl = ?, duration = ?, categoryId = ?, features = ? WHERE serviceId = ?',
      [name, description, price, imageUrl, duration, categoryId, featuresJson, serviceId]
    );

    res.status(200).json({ message: 'Service updated successfully' });
  } catch (err) {
    handleDatabaseError(err, res, 'Error updating service');
  }
});

// GET popular services (most booked)
router.get('/popular-services', async (req, res) => {
  const limit = parseInt(req.query.limit) || 10;

  try {
    const query = `
      SELECT services.*, COUNT(bookings.serviceId) AS bookingCount
      FROM services
      LEFT JOIN bookings ON services.serviceId = bookings.serviceId
      GROUP BY services.serviceId
      ORDER BY bookingCount DESC
      LIMIT ?
    `;
    const popularServices = await getRows(query, [limit]);

    res.status(200).json(formatServiceResults(popularServices));
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching popular services');
  }
});

// GET past services for a specific user
router.get('/past-services/:userId', async (req, res) => {
  const { userId } = req.params;

  if (!validateId(userId, res, 'User')) return;

  try {
    const query = `
      SELECT services.*, bookings.bookingDate
      FROM services
      JOIN bookings ON services.serviceId = bookings.serviceId
      WHERE bookings.userId = ?
      ORDER BY bookings.bookingDate DESC
    `;
    const pastServices = await getRows(query, [userId]);

    if (pastServices.length === 0) {
      return res.status(200).json({ message: 'No past services booked' });
    }

    res.status(200).json(formatServiceResults(pastServices));
  } catch (err) {
    handleDatabaseError(err, res, 'Error fetching past services');
  }
});

module.exports = router;
