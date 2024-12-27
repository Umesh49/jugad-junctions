const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

router.get('/schedules', async (req, res) => {
  const { providerId, date } = req.query;

  if (!providerId || !date) {
    return res.status(400).json({ message: 'providerId and date are required' });
  }

  try {
    const schedules = await getRows(
      'SELECT * FROM schedules WHERE providerId = ? AND availableDate = ?',
      [providerId, date]
    );

    if (schedules.length === 0) {
      // Create a new schedule entry for this date with all slots available
      const emptySlots = Array(12).fill(false);
      const newSchedule = {
        providerId: parseInt(providerId),
        availableDate: date,
        slots: JSON.stringify(emptySlots)
      };

      const result = await runQuery(
        'INSERT INTO schedules (providerId, availableDate, slots) VALUES (?, ?, ?)',
        [newSchedule.providerId, newSchedule.availableDate, newSchedule.slots]
      );

      return res.status(200).json([{
        scheduleId: result.lastID,
        ...newSchedule,
        slots: emptySlots
      }]);
    }

    const parsedSchedules = schedules.map(schedule => ({
      ...schedule,
      slots: JSON.parse(schedule.slots).map(slot =>
        typeof slot === 'string' ? slot.toLowerCase() === 'true' : slot
      )
    }));

    res.status(200).json(parsedSchedules);
  } catch (err) {
    console.error('Error fetching schedules:', err);
    res.status(500).json({ message: 'Error fetching schedules', error: err.message });
  }
});

router.post('/book-slot', async (req, res) => {
  const { scheduleId, slotIndex } = req.body;

  if (scheduleId == null || typeof slotIndex !== 'number' || slotIndex < 0 || slotIndex >= 12) {
    return res.status(400).json({ message: 'Invalid scheduleId or slot index' });
  }

  try {
    const schedules = await getRows(
      'SELECT * FROM schedules WHERE scheduleId = ?',
      [scheduleId]
    );

    if (schedules.length === 0) {
      return res.status(404).json({ message: 'Schedule not found' });
    }

    const schedule = schedules[0];
    const slots = JSON.parse(schedule.slots).map(slot =>
      typeof slot === 'string' ? slot.toLowerCase() === 'true' : slot
    );

    if (slots[slotIndex]) {
      return res.status(400).json({ message: 'Slot is already booked' });
    }

    slots[slotIndex] = true;

    await runQuery(
      'UPDATE schedules SET slots = ? WHERE scheduleId = ?',
      [JSON.stringify(slots), scheduleId]
    );

    res.status(200).json({
      message: 'Slot booked successfully',
      updatedSlots: slots
    });
  } catch (err) {
    console.error('Error booking slot:', err);
    res.status(500).json({ message: 'Error booking slot', error: err.message });
  }
});

module.exports = router;