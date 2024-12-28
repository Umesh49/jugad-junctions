const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// GET all payments for a specific user
router.get('/payments', async (req, res) => {
  const { userId } = req.query;
  if (!userId) {
    return res.status(400).json({ message: 'User ID is required' });
  }

  try {
    const payments = await getRows(
      'SELECT * FROM payments WHERE userId = ? ORDER BY paymentDate DESC',
      [userId]
    );
    res.status(200).json(payments);
  } catch (err) {
    console.error('Error fetching payments:', err);
    res.status(500).json({ message: 'Error fetching payments' });
  }
});

// GET a specific payment by ID
router.get('/payments/:paymentId', async (req, res) => {
  const { paymentId } = req.params;

  try {
    const payment = await getRows(
      'SELECT * FROM payments WHERE paymentId = ?',
      [paymentId]
    );

    if (payment.length === 0) {
      return res.status(404).json({ message: 'Payment not found' });
    }

    res.status(200).json(payment[0]);
  } catch (err) {
    console.error('Error fetching payment:', err);
    res.status(500).json({ message: 'Error fetching payment details' });
  }
});

// POST create a new payment
router.post('/payments', async (req, res) => {
  const {
    bookingId, userId, amount, status, paymentMethod, serviceId, providerId, transactionId
  } = req.body;

  console.log('Received payment request:', req.body);

  // Handle missing fields by assigning default values
  const processedBookingId = bookingId || 0; // Default bookingId if not provided
  const processedTransactionId = transactionId || 'unknown'; // Default transactionId if not provided

  // Ensure required fields are present
  if (!userId || !amount || !processedTransactionId) {
    console.log('Missing required fields:', { userId, amount, transactionId: processedTransactionId });
    return res.status(400).json({ message: 'Missing required fields' });
  }

  try {
    console.log('Inserting payment into database...');
    const result = await runQuery(
      `INSERT INTO payments (
        bookingId, userId, paymentDate, amount, status,
        paymentMethod, serviceId, providerId, transactionId
      ) VALUES (?, ?, datetime('now'), ?, ?, ?, ?, ?, ?)`,
      [processedBookingId, userId, amount, status, paymentMethod, serviceId, providerId, processedTransactionId]
    );

    console.log('Payment inserted, result:', result);

    // Update the condition to check for 'id' instead of 'insertId'
    const paymentId = result.id;
    if (paymentId) {
      console.log('Payment successfully created, returning payment ID:', paymentId);
      res.status(201).json({
        paymentId,
        bookingId: processedBookingId, // Return processed bookingId
        status: status === 'completed' ? 'confirmed' : 'failed'
      });
    } else {
      console.error('Failed to create payment record: Insert result does not contain an ID');
      throw new Error('Failed to create payment record');
    }
  } catch (err) {
    console.error('Error creating payment:', err);
    res.status(500).json({ message: 'Error creating payment', error: err.message });
  }
});

router.put('/payments/:paymentId', async (req, res) => {
  const { paymentId } = req.params;
  const { status } = req.body;

  try {
    // Update the payment status in the payments table
    await runQuery('UPDATE payments SET status = ? WHERE paymentId = ?', [status, paymentId]);

    res.status(200).json({ message: 'Payment status updated' });
  } catch (err) {
    console.error('Error updating payment status:', err);
    res.status(500).json({ message: 'Error updating payment status', error: err.message });
  }
});

module.exports = router;
