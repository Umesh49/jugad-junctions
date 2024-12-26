const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// Enhanced validation middleware
const validateAddressFields = (req, res, next) => {
  const { street, city, state, postalCode, country } = req.body;

  // Check for empty or whitespace-only strings
  if (!street?.trim() || !city?.trim() || !state?.trim() ||
      !postalCode?.trim() || !country?.trim()) {
    return res.status(400).json({
      message: 'Missing required address fields (street, city, state, postalCode, country)'
    });
  }

  // Sanitize inputs by trimming whitespace
  req.body.street = street.trim();
  req.body.city = city.trim();
  req.body.state = state.trim();
  req.body.postalCode = postalCode.trim();
  req.body.country = country.trim();

  next();
};

// Fetch addresses for a specific user
router.get('/users/:userId/addresses', async (req, res) => {
  const userId = parseInt(req.params.userId);

  if (isNaN(userId) || userId <= 0) {
    return res.status(400).json({ message: 'Invalid user ID' });
  }

  try {
    const query = `SELECT * FROM addresses WHERE userId = ? ORDER BY addressId DESC`;
    const addresses = await getRows(query, [userId]);

    // Return empty array instead of 404 for no addresses
    return res.status(200).json({
      addresses: addresses || [],
      message: addresses.length ? 'Addresses fetched successfully' : 'No addresses found'
    });
  } catch (err) {
    console.error('Error fetching addresses:', err.message);
    res.status(500).json({ message: 'Error fetching addresses' });
  }
});

// Add a new address for a user
router.post('/users/:userId/addresses', validateAddressFields, async (req, res) => {
  const userId = parseInt(req.params.userId);
  const { street, city, state, postalCode, country } = req.body;

  if (isNaN(userId) || userId <= 0) {
    return res.status(400).json({ message: 'Invalid user ID' });
  }

  try {
    // First check if user exists
    const userExists = await getRows('SELECT 1 FROM users WHERE userId = ?', [userId]);
    if (!userExists.length) {
      return res.status(404).json({ message: 'User not found' });
    }

    const query = `
      INSERT INTO addresses (userId, street, city, state, postalCode, country)
      VALUES (?, ?, ?, ?, ?, ?)
    `;
    const result = await runQuery(query, [userId, street, city, state, postalCode, country]);

    // Fetch the newly created address
    const newAddress = await getRows(
      'SELECT * FROM addresses WHERE addressId = ?',
      [result.insertId]
    );

    res.status(201).json({
      message: 'Address added successfully',
      address: newAddress[0]
    });
  } catch (err) {
    console.error('Error adding address:', err.message);
    res.status(500).json({ message: 'Error adding address' });
  }
});

// Edit address for a user
router.put('/users/:userId/addresses/:addressId', validateAddressFields, async (req, res) => {
  const userId = parseInt(req.params.userId);
  const addressId = parseInt(req.params.addressId);
  const { street, city, state, postalCode, country } = req.body;

  if (isNaN(userId) || userId <= 0 || isNaN(addressId) || addressId <= 0) {
    return res.status(400).json({ message: 'Invalid user ID or address ID' });
  }

  try {
    // First check if address exists and belongs to user
    const addressExists = await getRows(
      'SELECT 1 FROM addresses WHERE userId = ? AND addressId = ?',
      [userId, addressId]
    );

    if (!addressExists.length) {
      return res.status(404).json({
        message: 'Address not found or not associated with this user'
      });
    }

    const query = `
      UPDATE addresses
      SET street = ?, city = ?, state = ?, postalCode = ?, country = ?
      WHERE userId = ? AND addressId = ?
    `;
    await runQuery(query, [street, city, state, postalCode, country, userId, addressId]);

    // Fetch the updated address
    const updatedAddress = await getRows(
      'SELECT * FROM addresses WHERE addressId = ?',
      [addressId]
    );

    res.status(200).json({
      message: 'Address updated successfully',
      address: updatedAddress[0]
    });
  } catch (err) {
    console.error('Error updating address:', err.message);
    res.status(500).json({ message: 'Error updating address' });
  }
});

// Delete address for a user
router.delete('/users/:userId/addresses/:addressId', async (req, res) => {
  const userId = parseInt(req.params.userId);
  const addressId = parseInt(req.params.addressId);

  if (isNaN(userId) || userId <= 0 || isNaN(addressId) || addressId <= 0) {
    return res.status(400).json({ message: 'Invalid user ID or address ID' });
  }

  try {
    // First check if address exists and belongs to user
    const addressExists = await getRows(
      'SELECT 1 FROM addresses WHERE userId = ? AND addressId = ?',
      [userId, addressId]
    );

    if (!addressExists.length) {
      return res.status(404).json({
        message: 'Address not found or not associated with this user'
      });
    }

    await runQuery(
      'DELETE FROM addresses WHERE userId = ? AND addressId = ?',
      [userId, addressId]
    );

    res.status(200).json({ message: 'Address deleted successfully' });
  } catch (err) {
    console.error('Error deleting address:', err.message);
    res.status(500).json({ message: 'Error deleting address' });
  }
});

module.exports = router;