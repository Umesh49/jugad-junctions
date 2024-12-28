const express = require('express');
const cors = require('cors');
const path = require('path');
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
const utilsRoutes = require('./routes/utilsRoutes');
const config = require('./config');

const app = express();

app.use(express.json());

app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

app.use('/', categoryRoutes);
app.use('/', userRoutes);
app.use('/', serviceRoutes);
app.use('/', serviceProviderRoutes);
app.use('/', bookingRoutes);
app.use('/', paymentRoutes);
app.use('/', scheduleRoutes);
app.use('/', ratingReviewRoutes);
app.use('/', taskPhotoRoutes);
app.use('/', addressRoutes);
app.use('/', utilsRoutes);

app.get('/', (req, res) => {
  res.send('Welcome to the Node.js API server!');
});

app.use((req, res) => {
  res.status(404).json({ message: 'Resource not found' });
});

app.listen(config.port, config.serverIP, (err) => {
  if (err) {
    console.error(`Error starting server: ${err}`);
  } else {
    console.log(`Server is running on http://${config.serverIP}:${config.port}`);
  }
});
