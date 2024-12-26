const express = require('express');
const router = express.Router();
const Address = require('../models/Address');
const { body, validationResult } = require('express-validator');

// Helper function to handle errors
const handleError = (res, error, message = 'Internal Server Error', statusCode = 500) => {
  console.error(error);
  res.status(statusCode).json({ error: message });
};

// Fetch all addresses for a user
router.get('/:userId/addresses', async (req, res) => {
  try {
    const addresses = await Address.find({ userId: req.params.userId });
    res.status(200).json({ addresses });
  } catch (error) {
    handleError(res, error, 'Failed to fetch addresses');
  }
});

// Add a new address
router.post('/:userId/addresses', [
  body('street').notEmpty().withMessage('Street is required'),
  body('city').notEmpty().withMessage('City is required'),
  body('state').notEmpty().withMessage('State is required'),
  body('postalCode').notEmpty().withMessage('Postal code is required'),
  body('country').notEmpty().withMessage('Country is required')
], async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  const { street, city, state, postalCode, country } = req.body;
  try {
    const newAddress = new Address({
      userId: req.params.userId,
      street,
      city,
      state,
      postalCode,
      country
    });

    await newAddress.save();
    res.status(201).json({ address: newAddress });
  } catch (error) {
    handleError(res, error, 'Failed to add address');
  }
});

// Edit an address
router.put('/:userId/addresses/:addressId', [
  body('street').notEmpty().withMessage('Street is required'),
  body('city').notEmpty().withMessage('City is required'),
  body('state').notEmpty().withMessage('State is required'),
  body('postalCode').notEmpty().withMessage('Postal code is required'),
  body('country').notEmpty().withMessage('Country is required')
], async (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }

  const { street, city, state, postalCode, country } = req.body;
  try {
    const updatedAddress = await Address.findOneAndUpdate(
      { _id: req.params.addressId, userId: req.params.userId },
      { street, city, state, postalCode, country },
      { new: true }
    );

    if (!updatedAddress) return res.status(404).json({ error: 'Address not found' });

    res.status(200).json({ address: updatedAddress });
  } catch (error) {
    handleError(res, error, 'Failed to update address');
  }
});

// Delete an address
router.delete('/:userId/addresses/:addressId', async (req, res) => {
  try {
    const deletedAddress = await Address.findOneAndDelete({ _id: req.params.addressId, userId: req.params.userId });
    if (!deletedAddress) return res.status(404).json({ error: 'Address not found' });

    res.status(200).json({ message: 'Address deleted' });
  } catch (error) {
    handleError(res, error, 'Failed to delete address');
  }
});

module.exports = router;
