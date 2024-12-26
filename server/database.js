const sqlite3 = require('sqlite3').verbose();
const path = require('path');

// Path to your SQLite database file
const dbPath = path.resolve(__dirname, 'database.db');
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Could not connect to database:', err);
  } else {
    console.log('Connected to the SQLite database.');

    // Create tables if they don't exist
    db.run(`
      CREATE TABLE IF NOT EXISTS users (
        userId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT,
        imageUrl TEXT,
        createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        updatedAt DATETIME
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS addresses (
        addressId INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        street TEXT NOT NULL,
        city TEXT NOT NULL,
        state TEXT NOT NULL,
        postalCode TEXT NOT NULL,
        country TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (userId)
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS categories (
        categoryId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        icon TEXT,
        createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS services (
        serviceId INTEGER PRIMARY KEY AUTOINCREMENT,
        categoryId INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        imageUrl TEXT,
        duration INTEGER,
        createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        features TEXT,
        FOREIGN KEY (categoryId) REFERENCES categories (categoryId)
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS serviceProviders (
        providerId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        speciality TEXT,
        profileImage TEXT,
        rating REAL,
        createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS bookings (
        bookingId INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        serviceId INTEGER NOT NULL,
        providerId INTEGER NOT NULL,
        bookingDate DATETIME NOT NULL,
        status TEXT NOT NULL,
        totalPrice REAL NOT NULL,
        createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (userId) REFERENCES users (userId),
        FOREIGN KEY (serviceId) REFERENCES services (serviceId),
        FOREIGN KEY (providerId) REFERENCES serviceProviders (providerId)
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS payments (
        paymentId INTEGER PRIMARY KEY AUTOINCREMENT,
        bookingId INTEGER NOT NULL,
        userId INTEGER NOT NULL,
        paymentDate DATETIME,
        amount REAL NOT NULL,
        status TEXT NOT NULL,
        paymentMethod TEXT NOT NULL,
        FOREIGN KEY (bookingId) REFERENCES bookings (bookingId),
        FOREIGN KEY (userId) REFERENCES users (userId)
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS schedules (
        scheduleId INTEGER PRIMARY KEY AUTOINCREMENT,
        providerId INTEGER NOT NULL,
        availableDate DATETIME NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        status TEXT NOT NULL,
        createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (providerId) REFERENCES serviceProviders (providerId)
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS ratingReviews (
        reviewId INTEGER PRIMARY KEY AUTOINCREMENT,
        bookingId INTEGER NOT NULL,
        providerId INTEGER NOT NULL,
        userId INTEGER NOT NULL,
        rating REAL NOT NULL,
        reviewText TEXT,
        createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (bookingId) REFERENCES bookings (bookingId),
        FOREIGN KEY (providerId) REFERENCES serviceProviders (providerId),
        FOREIGN KEY (userId) REFERENCES users (userId)
      )
    `);

    db.run(`
      CREATE TABLE IF NOT EXISTS taskPhotos (
        photoId INTEGER PRIMARY KEY AUTOINCREMENT,
        bookingId INTEGER NOT NULL,
        providerId INTEGER NOT NULL,
        photoType TEXT NOT NULL,
        photoUrl TEXT NOT NULL,
        uploadedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (bookingId) REFERENCES bookings (bookingId),
        FOREIGN KEY (providerId) REFERENCES serviceProviders (providerId)
      )
    `);
  }
});

// Helper function to execute queries
const runQuery = (query, params = []) => {
  return new Promise((resolve, reject) => {
    db.run(query, params, function (err) {
      if (err) reject(err);
      else resolve({ id: this.lastID });
    });
  });
};

// Helper function to get rows from a query
const getRows = (query, params = []) => {
  return new Promise((resolve, reject) => {
    db.all(query, params, (err, rows) => {
      if (err) reject(err);
      else resolve(rows);
    });
  });
};

module.exports = { db, runQuery, getRows };
