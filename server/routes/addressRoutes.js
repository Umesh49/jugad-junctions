const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// Enhanced validation middleware
const validateAddressFields = (req, res, next) => {
  const { street, city, state, postalCode, country } = req.body;

  // Check for missing or empty required fields
  if (![street, city, state, postalCode, country].every(field => field?.trim())) {
    return res.status(400).json({
      message: 'Missing or empty required address fields (street, city, state, postalCode, country)'
    });
  }

  // Sanitize inputs by trimming whitespace
  req.body = {
    street: street.trim(),
    city: city.trim(),
    state: state.trim(),
    postalCode: postalCode.trim(),
    country: country.trim()
  };

  next();
};

// Utility function to validate and fetch user
const validateAndFetchUser = async (userId) => {
  if (isNaN(userId) || userId <= 0) return null;
  const user = await getRows('SELECT 1 FROM users WHERE userId = ?', [userId]);
  return user.length ? user : null;
};

// Fetch addresses for a specific user
router.get('/users/:userId/addresses', async (req, res) => {
  const userId = parseInt(req.params.userId);

  const user = await validateAndFetchUser(userId);
  if (!user) return res.status(400).json({ message: 'Invalid user ID' });

  try {
    const query = `SELECT * FROM addresses WHERE userId = ? ORDER BY addressId DESC`;
    const addresses = await getRows(query, [userId]);
    res.status(200).json({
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

  const user = await validateAndFetchUser(userId);
  if (!user) return res.status(404).json({ message: 'User not found' });

  try {
    const query = `INSERT INTO addresses (userId, street, city, state, postalCode, country) VALUES (?, ?, ?, ?, ?, ?)`;
    const result = await runQuery(query, [userId, street, city, state, postalCode, country]);

    const newAddress = await getRows('SELECT * FROM addresses WHERE addressId = ?', [result.insertId]);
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

  if (isNaN(userId) || isNaN(addressId) || userId <= 0 || addressId <= 0) {
    return res.status(400).json({ message: 'Invalid user ID or address ID' });
  }

  try {
    const addressExists = await getRows('SELECT 1 FROM addresses WHERE userId = ? AND addressId = ?', [userId, addressId]);
    if (!addressExists.length) {
      return res.status(404).json({ message: 'Address not found or not associated with this user' });
    }

    const query = `UPDATE addresses SET street = ?, city = ?, state = ?, postalCode = ?, country = ? WHERE userId = ? AND addressId = ?`;
    await runQuery(query, [street, city, state, postalCode, country, userId, addressId]);

    const updatedAddress = await getRows('SELECT * FROM addresses WHERE addressId = ?', [addressId]);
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

  if (isNaN(userId) || isNaN(addressId) || userId <= 0 || addressId <= 0) {
    return res.status(400).json({ message: 'Invalid user ID or address ID' });
  }

  try {
    const addressExists = await getRows('SELECT 1 FROM addresses WHERE userId = ? AND addressId = ?', [userId, addressId]);
    if (!addressExists.length) {
      return res.status(404).json({ message: 'Address not found or not associated with this user' });
    }

    await runQuery('DELETE FROM addresses WHERE userId = ? AND addressId = ?', [userId, addressId]);
    res.status(200).json({ message: 'Address deleted successfully' });
  } catch (err) {
    console.error('Error deleting address:', err.message);
    res.status(500).json({ message: 'Error deleting address' });
  }
});

module.exports = router;
