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

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    // Create uploads directory if it doesn't exist
    const uploadDir = path.join(__dirname, '..', 'uploads', 'profiles');
    fs.mkdir(uploadDir, { recursive: true })
      .then(() => cb(null, uploadDir))
      .catch(err => cb(err));
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}${path.extname(file.originalname)}`;
    cb(null, uniqueSuffix);
  }
});
const fileFilter = (req, file, cb) => {
  console.log('Uploaded file:', file);
  console.log('MIME type:', file.mimetype);

  const validImageTypes = [
    'image/jpeg',
    'image/png',
    'image/gif',
    'image/webp',
    'image/svg+xml',
    'image/jpg'
  ];

  if (!file) {
    return cb(new Error('No file uploaded'), false);
  }

  if (validImageTypes.includes(file.mimetype.toLowerCase())) {
    return cb(null, true);
  }

  cb(new Error('Invalid file type. Only image files (JPEG, PNG, GIF, WebP, SVG) are allowed.'), false);
};

const upload = multer({
  storage,
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB
  },
  fileFilter
});

// GET user by userId
router.get('/users/:userId', async (req, res) => {
  const { userId } = req.params;

  if (isNaN(userId)) {
    return res.status(400).json({ message: 'Invalid user ID format' });
  }

  try {
    const query = `
      SELECT userId, name, email, phone, imageUrl, createdAt, updatedAt
      FROM users
      WHERE userId = ?`;

    const user = await getRows(query, [userId]);

    if (user.length === 0) {
      return res.status(404).json({ message: 'User not found' });
    }

    res.status(200).json(user[0]);
  } catch (err) {
    console.error('Error fetching user:', err);
    res.status(500).json({
      message: 'Internal server error',
      error: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
  }
});

// PUT to update user
router.put('/users/:userId', async (req, res) => {
  const { userId } = req.params;
  const { name, email, phone, imageUrl } = req.body;

  if (isNaN(userId)) {
    return res.status(400).json({ message: 'Invalid user ID format' });
  }

  try {
    const query = `
      UPDATE users
      SET name = ?, email = ?, phone = ?, imageUrl = ?, updatedAt = CURRENT_TIMESTAMP
      WHERE userId = ?`;

    const result = await runQuery(query, [name, email, phone, imageUrl, userId]);

    if (result.affectedRows === 0) {
      return res.status(404).json({ message: 'User not found' });
    }

    const updatedUser = await getRows(`
      SELECT userId, name, email, phone, imageUrl, createdAt, updatedAt
      FROM users
      WHERE userId = ?`, [userId]);

    res.status(200).json({
      message: 'User updated successfully',
      user: updatedUser[0]
    });
  } catch (err) {
    console.error('Error updating user:', err);
    res.status(500).json({
      message: 'Internal server error',
      error: process.env.NODE_ENV === 'development' ? err.message : undefined
    });
  }
});


// POST route for uploading profile image
router.post('/upload-profile-image', upload.single('file'), async (req, res) => {
  try {
    // Debugging: Log the uploaded file details
    console.log('Uploaded file details:', req.file);

    // If file is not uploaded, return an error
    if (!req.file) {
      return res.status(400).json({ message: 'No file uploaded' });
    }

    const userId = req.body.userId; // Make sure to send userId from client
    if (!userId) {
      return res.status(400).json({ message: 'User ID is required' });
    }

    // Construct the image URL based on the uploaded file
    const imageUrl = `uploads/profiles/${req.file.filename}`;

    // Debugging: Log the constructed image URL
    console.log('Constructed image URL:', imageUrl);

    // Update the user's imageUrl in the database
    const updateQuery = `
      UPDATE users
      SET imageUrl = ?, updatedAt = CURRENT_TIMESTAMP
      WHERE userId = ?
    `;

    const result = await runQuery(updateQuery, [imageUrl, userId]);

    // Debugging: Log the update result
    console.log('Update query result:', result);

    // Get the updated user data from the database
    const userQuery = `
      SELECT userId, name, email, phone, imageUrl, createdAt, updatedAt
      FROM users
      WHERE userId = ?
    `;

    const updatedUser = await getRows(userQuery, [userId]);

    // If no user is found, return an error
    if (updatedUser.length === 0) {
      return res.status(404).json({ message: 'User not found' });
    }

    // Return success response with updated user data
    res.status(200).json({
      message: 'Image uploaded and user updated successfully',
      imageUrl,
      user: updatedUser[0],
    });

  } catch (err) {
    // Log any errors for debugging
    console.error('Error in upload-profile-image:', err);

    // Send a 500 error response with the error message for debugging
    res.status(500).json({
      message: 'Failed to upload image and update user',
      error: process.env.NODE_ENV === 'development' ? err.message : undefined,
    });
  }
});


// Error handling for Multer
router.use((err, req, res, next) => {
  if (err instanceof multer.MulterError) {
    if (err.code === 'LIMIT_FILE_SIZE') {
      return res.status(400).json({
        message: 'File size is too large. Maximum allowed size is 5MB.',
      });
    }
  }

  console.error('Error in file upload:', err);
  res.status(500).json({
    message: 'Internal server error',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined,
  });
});

module.exports = router;
