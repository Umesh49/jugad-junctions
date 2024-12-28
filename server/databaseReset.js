const sqlite3 = require('sqlite3').verbose();

const db = new sqlite3.Database('./database.db', (err) => {
  if (err) {
    console.error('Error connecting to database:', err);
    return;
  }
  console.log('Connected to the database.');

  const dropTables = [
    'DROP TABLE IF EXISTS users;',
    'DROP TABLE IF EXISTS addresses;',
    'DROP TABLE IF EXISTS categories;',
    'DROP TABLE IF EXISTS services;',
    'DROP TABLE IF EXISTS serviceProviders;',
    'DROP TABLE IF EXISTS schedules;',
    'DROP TABLE IF EXISTS bookings;',
    'DROP TABLE IF EXISTS payments;',
    'DROP TABLE IF EXISTS ratingReviews;',
    'DROP TABLE IF EXISTS taskPhotos;',
    'DROP TABLE IF EXISTS otp_codes;'
  ];

const createTables = [
  `CREATE TABLE users (
     userId INTEGER PRIMARY KEY AUTOINCREMENT,
     name TEXT NOT NULL,
     email TEXT UNIQUE NOT NULL,
     phone TEXT,
     password TEXT,
     createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
     updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
     imageUrl TEXT
   );`,

    `CREATE TABLE addresses (
      addressId INTEGER PRIMARY KEY AUTOINCREMENT,
      userId INTEGER,
      street TEXT NOT NULL,
      city TEXT NOT NULL,
      state TEXT NOT NULL,
      postalCode TEXT NOT NULL,
      country TEXT NOT NULL,
      FOREIGN KEY (userId) REFERENCES users(userId) ON DELETE CASCADE
    );`,

    `CREATE TABLE categories (
      categoryId INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      description TEXT,
      icon TEXT,
      createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
    );`,

    `CREATE TABLE services (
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
     );`,

    `CREATE TABLE serviceProviders (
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
     );
`,

    `CREATE TABLE schedules (
         scheduleId INTEGER PRIMARY KEY AUTOINCREMENT,
         providerId INTEGER NOT NULL,
         availableDate DATE NOT NULL,
         slots TEXT NOT NULL,
         createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
         FOREIGN KEY (providerId) REFERENCES serviceProviders(providerId)
     );`,

    `CREATE TABLE bookings (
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
    );`,

    `CREATE TABLE payments (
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
     );`,

    `CREATE TABLE ratingReviews (
       reviewId INTEGER PRIMARY KEY AUTOINCREMENT,
       bookingId INTEGER NOT NULL,
       providerId INTEGER NOT NULL,
       userId INTEGER NOT NULL,
       rating REAL NOT NULL,
       reviewText TEXT,
       createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
       FOREIGN KEY (bookingId) REFERENCES bookings(bookingId),
       FOREIGN KEY (providerId) REFERENCES serviceProviders(providerId),
       FOREIGN KEY (userId) REFERENCES users(userId),
       UNIQUE (bookingId)
    );`,

    `CREATE TABLE taskPhotos (
      photoId INTEGER PRIMARY KEY AUTOINCREMENT,
      bookingId INTEGER NOT NULL,
      providerId INTEGER NOT NULL,
      photoType TEXT NOT NULL,
      photoUrl TEXT NOT NULL,
      uploadedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (bookingId) REFERENCES bookings(bookingId),
      FOREIGN KEY (providerId) REFERENCES serviceProviders(providerId)
    );`,

  ];

  const runQuery = (query) => {
    return new Promise((resolve, reject) => {
      db.run(query, (err) => {
        if (err) reject(err);
        else resolve();
      });
    });
  };

  const resetDatabase = async () => {
    try {
      for (const query of dropTables) {
        await runQuery(query);
        console.log(`Dropped: ${query}`);
      }

      for (const query of createTables) {
        await runQuery(query);
        const tableName = query.split(' ')[2]; // Safe extraction of table name
        console.log(`Created: ${tableName}`);
      }

      console.log('Database reset completed.');
    } catch (error) {
      console.error('Error during database reset:', error);
    } finally {
      db.close((err) => {
        if (err) console.error('Error closing database connection:', err);
        else console.log('Database connection closed.');
      });
    }
  };

  resetDatabase();
});
