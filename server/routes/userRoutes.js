const express = require('express');
const multer = require('multer');
const { runQuery, getRows } = require('../database');
const path = require('path');
const router = express.Router();

// Configure multer for image upload
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, 'uploads/'); // Save images to 'uploads' folder
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, file.fieldname + '-' + uniqueSuffix + path.extname(file.originalname));
  }
});

const upload = multer({ storage: storage });

// GET user by userId
router.get('/users/:userId', async (req, res) => {
  const { userId } = req.params;

  if (isNaN(userId)) {
    return res.status(400).json({ message: 'Invalid user ID' });
  }

  try {
    const userQuery = `
      SELECT userId, name, email, phone, imageUrl, createdAt, updatedAt
      FROM users
      WHERE userId = ?`;

    const user = await getRows(userQuery, [userId]);

    if (user.length === 0) {
      return res.status(404).json({ message: 'User not found' });
    }

    res.status(200).json(user[0]); // Return the first user object from the query
  } catch (err) {
    console.error('Error fetching user:', err.message);
    res.status(500).json({ message: 'Error fetching user', error: err.message });
  }
});

// PUT to update user details (handles both personal details and image URL)
router.put('/users/:userId', async (req, res) => {
  const { userId } = req.params;
  const { name, email, phone, imageUrl } = req.body;

  if (isNaN(userId)) {
    return res.status(400).json({ message: 'Invalid user ID' });
  }

  try {
    const result = await runQuery(
      'UPDATE users SET name = ?, email = ?, phone = ?, imageUrl = ?, updatedAt = CURRENT_TIMESTAMP WHERE userId = ?',
      [name, email, phone, imageUrl || null, userId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'User not found' });
    }

    res.status(200).json({ message: 'User updated successfully' });
  } catch (err) {
    console.error('Error updating user:', err.message);
    res.status(500).json({ message: 'Error updating user', error: err.message });
  }
});

// Route to handle profile image upload
router.post('/upload-profile-image', upload.single('file'), async (req, res) => {
  if (!req.file) {
    return res.status(400).json({ message: 'No file uploaded. Please upload an image.' });
  }

  const imageUrl = `/uploads/${req.file.filename}`;

  res.status(200).json({ message: 'Image uploaded successfully', imageUrl });
});

module.exports = router;
