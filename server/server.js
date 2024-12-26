const express = require('express');
const cors = require('cors');  // Import CORS middleware
const path = require('path');  // To resolve file paths
const userRoutes = require('./routes/userRoutes');
const categoryRoutes = require('./routes/categoryRoutes');
const serviceRoutes = require('./routes/serviceRoutes');
const serviceProviderRoutes = require('./routes/serviceProviderRoutes');
const bookingRoutes = require('./routes/bookingRoutes');
const paymentRoutes = require('./routes/paymentRoutes');
const scheduleRoutes = require('./routes/scheduleRoutes');
const ratingReviewRoutes = require('./routes/ratingReviewRoutes');
const taskPhotoRoutes = require('./routes/taskPhotoRoutes');
const addressRoutes = require('./routes/addressRoutes');

// Importing configuration
const config = require('./config');

const app = express();

// Middleware to parse JSON requests
app.use(express.json());

// CORS configuration
app.use(cors({
  origin: '*', // You might want to restrict this in production
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

// Serve static files (images, etc.) from the 'uploads' directory
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Use routes
app.use('/', categoryRoutes);
app.use('/', userRoutes);
app.use('/', serviceRoutes);
app.use('/', serviceProviderRoutes);
app.use('/', bookingRoutes);
app.use('/', paymentRoutes);
app.use('/', scheduleRoutes);
app.use('/', ratingReviewRoutes);
app.use('/', taskPhotoRoutes);
app.use('/', addressRoutes);  // Ensure the path matches

// Root route for a basic test
app.get('/', (req, res) => {
  res.send('Welcome to the Node.js API server!');
});

// Start the server using the IP and port from config.js
app.listen(config.port, config.serverIP, (err) => {
  if (err) {
    console.error(`Error starting server: ${err}`);
  } else {
    console.log(`Server is running on http://${config.serverIP}:${config.port}`);
  }
});
