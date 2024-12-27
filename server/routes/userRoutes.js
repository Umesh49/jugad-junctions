const cors = require('cors');
const express = require('express');
const multer = require('multer');
const path = require('path');
const fs = require('fs').promises;
const { runQuery, getRows } = require('../database');
const config = require('../config');
const router = express.Router();

// Enable CORS for all origins
router.use(cors());

// Configure multer with file size and type validation
const storage = multer.diskStorage({
  destination: async (req, file, cb) => {
    const uploadDir = 'uploads/profiles/';
    try {
      await fs.mkdir(uploadDir, { recursive: true });
      cb(null, uploadDir);
    } catch (error) {
      cb(error, null);
    }
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1E9)}`;
    cb(null, `profile-${uniqueSuffix}${path.extname(file.originalname)}`);
  }
});

const fileFilter = (req, file, cb) => {
  const allowedTypes = ['image/jpeg', 'image/png', 'image/gif'];
  if (allowedTypes.includes(file.mimetype)) {
    cb(null, true);
  } else {
    cb(new Error('Invalid file type. Only JPEG, PNG, and GIF are allowed.'), false);
  }
};

const upload = multer({
  storage: storage,
  limits: {
    fileSize: 5 * 1024 * 1024 // 5MB
  },
  fileFilter: fileFilter
});

// GET user by userId (public access)
router.get('/users/:userId', async (req, res) => {
  const { userId } = req.params;

  if (isNaN(userId)) {
    return res.status(400).json({ message: 'Invalid user ID format' });
  }

  try {
    const userQuery = `
      SELECT u.userId, u.name, u.email, u.phone, u.imageUrl,
             u.createdAt, u.updatedAt
      FROM users u
      WHERE u.userId = ?`;

    const user = await getRows(userQuery, [userId]);

    if (user.length === 0) {
      return res.status(404).json({ message: 'User not found' });
    }

    res.status(200).json(user[0]);
  } catch (err) {
    console.error('Error fetching user:', err);
    res.status(500).json({
      message: 'Internal server error while fetching user',
      error: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
  }
});

// PUT to update user (public access without auth)
router.put('/users/:userId', async (req, res) => {
  const { userId } = req.params;
  const { name, email, phone, imageUrl } = req.body;

  if (isNaN(userId)) {
    return res.status(400).json({ message: 'Invalid user ID format' });
  }

  try {
    const updateQuery = `
      UPDATE users
      SET name = ?,
          email = ?,
          phone = ?,
          imageUrl = ?,
          updatedAt = CURRENT_TIMESTAMP
      WHERE userId = ?`;

    const result = await runQuery(updateQuery, [name, email, phone, imageUrl, userId]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Fetch and return updated user data
    const updatedUser = await getRows('SELECT userId, name, email, phone, imageUrl, createdAt, updatedAt FROM users WHERE userId = ?', [userId]);
    res.status(200).json({
      message: 'User updated successfully',
      user: updatedUser[0]
    });
  } catch (err) {
    console.error('Error updating user:', err);
    res.status(500).json({
      message: 'Internal server error while updating user',
      error: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
  }
});

// POST to upload profile image (public access without auth)
router.post('/upload-profile-image', upload.single('file'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ message: 'No file uploaded' });
    }

    const baseUrl = `http://${config.serverIP}:${config.port}/uploads/profiles/`;
    const imageUrl = `${baseUrl}/${req.file.filename}`;

    res.status(200).json({
      message: 'Image uploaded successfully',
      imageUrl: imageUrl
    });
  } catch (err) {
    console.error('Error uploading image:', err);
    res.status(500).json({
      message: 'Internal server error while uploading image',
      error: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
  }
});

module.exports = router;
