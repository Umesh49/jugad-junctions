const sqlite3 = require('sqlite3').verbose();
const path = require('path');

// Path to your SQLite database file
const dbPath = path.resolve(__dirname, 'database.db');
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Could not connect to database:', err);
  } else {
    console.log('Connected to the SQLite database.');

    // Table creation queries with IF NOT EXISTS
    const tables = [
      `CREATE TABLE IF NOT EXISTS users (
         userId INTEGER PRIMARY KEY AUTOINCREMENT,
         name TEXT NOT NULL,
         email TEXT UNIQUE NOT NULL,
         phone TEXT,
         password TEXT NOT NULL,
         createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         imageUrl TEXT
       )`,
      `CREATE TABLE IF NOT EXISTS addresses (
         addressId INTEGER PRIMARY KEY AUTOINCREMENT,
         userId INTEGER,
         street TEXT NOT NULL,
         city TEXT NOT NULL,
         state TEXT NOT NULL,
         postalCode TEXT NOT NULL,
         country TEXT NOT NULL,
         FOREIGN KEY (userId) REFERENCES users(userId) ON DELETE CASCADE
       )`,
      `CREATE TABLE IF NOT EXISTS categories (
         categoryId INTEGER PRIMARY KEY AUTOINCREMENT,
         name TEXT NOT NULL,
         description TEXT,
         icon TEXT,
         createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
       )`,
      `CREATE TABLE IF NOT EXISTS services (
         serviceId INTEGER PRIMARY KEY AUTOINCREMENT,
         categoryId INTEGER NOT NULL,
         name TEXT NOT NULL,
         description TEXT NOT NULL,
         longDescription TEXT,
         price REAL NOT NULL,
         imageUrl TEXT,
         duration INTEGER,
         features TEXT DEFAULT '[]',
         createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         rating REAL DEFAULT 0,
         FOREIGN KEY (categoryId) REFERENCES categories(categoryId)
       )`,
      `CREATE TABLE IF NOT EXISTS serviceProviders (
         providerId INTEGER PRIMARY KEY AUTOINCREMENT,
         name TEXT NOT NULL,
         phone TEXT,
         email TEXT,
         speciality TEXT NOT NULL,
         profileImage TEXT,
         rating REAL,
         price REAL,
         experience INTEGER,
         reviews INTEGER,
         serviceId INTEGER REFERENCES services(serviceId),
         createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         averageRating REAL,
         reviewCount INTEGER
       )`,
      `CREATE TABLE IF NOT EXISTS bookings (
         bookingId INTEGER PRIMARY KEY AUTOINCREMENT,
         userId INTEGER NOT NULL,
         providerId INTEGER NOT NULL,
         serviceId INTEGER NOT NULL,
         bookingDate TEXT NOT NULL,
         totalPrice REAL NOT NULL,
         status TEXT NOT NULL,
         time TEXT,
         addressId INTEGER,
         scheduleId INTEGER,
         createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         FOREIGN KEY (userId) REFERENCES users(userId),
         FOREIGN KEY (providerId) REFERENCES serviceProviders(providerId),
         FOREIGN KEY (serviceId) REFERENCES services(serviceId),
         FOREIGN KEY (addressId) REFERENCES addresses(addressId),
         FOREIGN KEY (scheduleId) REFERENCES schedules(scheduleId)
       )`,
      `CREATE TABLE IF NOT EXISTS payments (
         paymentId INTEGER PRIMARY KEY AUTOINCREMENT,
         bookingId INTEGER NOT NULL,
         userId INTEGER NOT NULL,
         paymentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
         amount REAL NOT NULL,
         status TEXT NOT NULL,
         paymentMethod TEXT NOT NULL,
         serviceId INTEGER,
         providerId INTEGER,
         transactionId TEXT,
         FOREIGN KEY (bookingId) REFERENCES bookings(bookingId),
         FOREIGN KEY (userId) REFERENCES users(userId),
         FOREIGN KEY (serviceId) REFERENCES services(serviceId),
         FOREIGN KEY (providerId) REFERENCES serviceProviders(providerId)
       )`,
      `CREATE TABLE IF NOT EXISTS schedules (
         scheduleId INTEGER PRIMARY KEY AUTOINCREMENT,
         providerId INTEGER NOT NULL,
         availableDate DATE NOT NULL,
         slots TEXT NOT NULL,
         createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         FOREIGN KEY (providerId) REFERENCES serviceProviders(providerId)
       )`,
      `CREATE TABLE IF NOT EXISTS ratingReviews (
         reviewId INTEGER PRIMARY KEY AUTOINCREMENT,
         bookingId INTEGER NOT NULL,
         providerId INTEGER NOT NULL,
         userId INTEGER NOT NULL,
         rating REAL NOT NULL,
         reviewText TEXT,
         createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         FOREIGN KEY (bookingId) REFERENCES bookings(bookingId),
         FOREIGN KEY (providerId) REFERENCES serviceProviders(providerId),
         FOREIGN KEY (userId) REFERENCES users(userId)
       )`,
      `CREATE TABLE IF NOT EXISTS taskPhotos (
         photoId INTEGER PRIMARY KEY AUTOINCREMENT,
         bookingId INTEGER NOT NULL,
         providerId INTEGER NOT NULL,
         photoType TEXT NOT NULL,
         photoUrl TEXT NOT NULL,
         uploadedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         FOREIGN KEY (bookingId) REFERENCES bookings(bookingId),
         FOREIGN KEY (providerId) REFERENCES serviceProviders(providerId)
       )`,
    ];

    // Execute each table creation query
    tables.forEach((query) => db.run(query));
  }
});

// Export database helper functions
const runQuery = (query, params = []) => {
  return new Promise((resolve, reject) => {
    db.run(query, params, function (err) {
      if (err) reject(err);
      else resolve({ id: this.lastID });
    });
  });
};

const getRow = (query, params = []) => {
  return new Promise((resolve, reject) => {
    db.get(query, params, (err, row) => {
      if (err) reject(err);
      else resolve(row);
    });
  });
};

const getRows = (query, params = []) => {
  return new Promise((resolve, reject) => {
    db.all(query, params, (err, rows) => {
      if (err) reject(err);
      else resolve(rows);
    });
  });
};

module.exports = { db, runQuery, getRow, getRows };
