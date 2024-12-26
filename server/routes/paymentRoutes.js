const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

// GET all payments for a specific user, sorted by the most recent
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

// POST create new payment
router.post('/payments', async (req, res) => {
  const {
    bookingId,
    userId,
    paymentDate,
    amount,
    status,
    paymentMethod,
    serviceId,
    providerId
  } = req.body;

  // Validate required fields
  if (!bookingId || !userId || !amount || !status || !paymentMethod) {
    return res.status(400).json({
      message: 'Required fields missing',
      required: ['bookingId', 'userId', 'amount', 'status', 'paymentMethod']
    });
  }

  try {
    // Use current timestamp if paymentDate not provided
    const finalPaymentDate = paymentDate || new Date().toISOString();

    const result = await runQuery(
      `INSERT INTO payments (
        bookingId,
        userId,
        paymentDate,
        amount,
        status,
        paymentMethod,
        serviceId,
        providerId
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        bookingId,
        userId,
        finalPaymentDate,
        amount,
        status,
        paymentMethod,
        serviceId,
        providerId
      ]
    );

    const newPayment = {
      paymentId: result.insertId,
      bookingId,
      userId,
      paymentDate: finalPaymentDate,
      amount,
      status,
      paymentMethod,
      serviceId,
      providerId
    };

    res.status(201).json(newPayment);
  } catch (err) {
    console.error('Error creating payment:', err);
    res.status(500).json({ message: 'Error creating payment record' });
  }
});

// PUT update payment status
router.put('/payments/:paymentId', async (req, res) => {
  const { paymentId } = req.params;
  const {
    status,
    paymentDate,
    amount,
    paymentMethod
  } = req.body;

  try {
    // First check if payment exists
    const existingPayment = await getRows(
      'SELECT * FROM payments WHERE paymentId = ?',
      [paymentId]
    );

    if (existingPayment.length === 0) {
      return res.status(404).json({ message: 'Payment not found' });
    }

    // Update payment with new values or keep existing ones
    const updateResult = await runQuery(
      `UPDATE payments
       SET status = ?,
           paymentDate = ?,
           amount = ?,
           paymentMethod = ?
       WHERE paymentId = ?`,
      [
        status || existingPayment[0].status,
        paymentDate || existingPayment[0].paymentDate,
        amount || existingPayment[0].amount,
        paymentMethod || existingPayment[0].paymentMethod,
        paymentId
      ]
    );

    if (updateResult.affectedRows === 0) {
      return res.status(400).json({ message: 'Payment update failed' });
    }

    const updatedPayment = await getRows(
      'SELECT * FROM payments WHERE paymentId = ?',
      [paymentId]
    );

    res.status(200).json(updatedPayment[0]);
  } catch (err) {
    console.error('Error updating payment:', err);
    res.status(500).json({ message: 'Error updating payment' });
  }
});

module.exports = router;