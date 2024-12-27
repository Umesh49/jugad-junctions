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

//post payment
router.post('/payments', async (req, res) => {
  const { bookingId, userId, paymentDate, amount, status, paymentMethod, serviceId, providerId, transactionId } = req.body;

  console.log('Payment creation request:', req.body);

  try {
    const result = await runQuery(
      `INSERT INTO payments (
        bookingId, userId, paymentDate, amount, status, paymentMethod, serviceId, providerId, transactionId
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [bookingId, userId, paymentDate || new Date().toISOString(), amount, status, paymentMethod, serviceId, providerId, transactionId]
    );

    console.log('Payment created successfully:', result);

    res.status(201).json({
      paymentId: result.insertId,
      bookingId,
      userId,
      paymentDate,
      amount,
      status,
      paymentMethod,
      serviceId,
      providerId,
      transactionId
    });
  } catch (err) {
    console.error('Error creating payment:', err); // Enhanced error logging
    res.status(500).json({ message: 'Error creating payment record', error: err.message });
  }
});
module.exports = router;
