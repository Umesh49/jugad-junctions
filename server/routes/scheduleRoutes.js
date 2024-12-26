const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();
// GET all schedules for a specific provider
router.get('/schedules', async (req, res) => {
  const { providerId, date } = req.query; // added date as query parameter
  try {
    // Fetch schedules based on the providerId and date
    const schedules = await getRows(
      'SELECT * FROM schedules WHERE providerId = ? AND availableDate = ?',
      [providerId, date] // Pass both providerId and date for filtering
    );
    res.status(200).json(schedules);
  } catch (err) {
    console.error('Error fetching schedules:', err);
    res.status(500).json({ message: 'Error fetching schedules', error: err });
  }
});

// POST a new schedule (for provider/admin use)
router.post('/schedules', async (req, res) => {
  const { providerId, availableDate, startTime, endTime, status } = req.body;
  try {
    const result = await runQuery(
      'INSERT INTO schedules (providerId, availableDate, startTime, endTime, status) VALUES (?, ?, ?, ?, ?)',
      [providerId, availableDate, startTime, endTime, status]
    );
    res.status(201).json({ id: result.insertId, providerId, availableDate, startTime, endTime, status });
  } catch (err) {
    res.status(500).json({ message: 'Error adding schedule', error: err });
  }
});



module.exports = router;
