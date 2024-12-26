const sqlite3 = require('sqlite3').verbose();
const db = new sqlite3.Database('./database.db', (err) => {
  if (err) {
    console.error('Could not connect to database:', err);
    return;
  }

  console.log('Connected to the SQLite database.');

  const insertData = [
    // Users
    `INSERT INTO users (name, email, phone, password, imageUrl) VALUES
        ('John Doe', 'john.doe@example.com', '555-1234', 'password123', 'server/uploads/profiles/john.jpg'),
        ('Jane Smith', 'jane.smith@example.com', '555-5678', 'password456', 'server/uploads/profiles/jane.jpg'),
        ('Michael Johnson', 'michael.johnson@example.com', '555-8765', 'password789', 'server/uploads/profiles/michael.jpg'),
        ('Sarah Lee', 'sarah.lee@example.com', '555-4321', 'password101', 'server/uploads/profiles/sarah.jpg'),
        ('David Brown', 'david.brown@example.com', '555-8769', 'password202', 'server/uploads/profiles/david.jpg');`,

    // Addresses
    `INSERT INTO addresses (userId, street, city, state, postalCode, country) VALUES
        (1, '123 Elm Street', 'Springfield', 'IL', '62701', 'USA'),
        (2, '456 Oak Avenue', 'Chicago', 'IL', '60601', 'USA'),
        (3, '789 Pine Road', 'San Francisco', 'CA', '94105', 'USA'),
        (4, '101 Maple Drive', 'Los Angeles', 'CA', '90001', 'USA'),
        (5, '202 Birch Boulevard', 'New York', 'NY', '10001', 'USA');`,

    // Categories
    `INSERT INTO categories (name, description, icon) VALUES
        ('Home Services', 'Services for home repair and maintenance', 'server/uploads/categories/home.png'),
        ('Beauty', 'Beauty and wellness services', 'server/uploads/categories/beauty.png'),
        ('Automotive', 'Car repair and maintenance services', 'server/uploads/categories/automobile.png'),
        ('Health', 'Medical and health-related services', 'server/uploads/categories/health.png'),
        ('Education', 'Tutoring and educational services', 'server/uploads/categories/education.png');`,

    // Services
    `INSERT INTO services (categoryId, name, description, price, imageUrl, duration) VALUES
        (1, 'Plumbing', 'Expert plumbing services for homes', 100.00, 'server/uploads/service/plumbing.png', 120),
        (2, 'Haircut', 'Professional haircut and styling', 50.00, 'server/uploads/service/haircut.png', 45),
        (3, 'Car Repair', 'Car repairs including engine and transmission', 200.00, 'server/uploads/service/car-repair.png', 180),
        (4, 'Physiotherapy', 'Rehabilitation services for physical injuries', 75.00, 'server/uploads/service/physiotherapy.png', 60),
        (5, 'Math Tutoring', 'Private math tutoring for all levels', 30.00, 'server/uploads/service/maths-tutor.png', 60);`,

    // Service Providers
    `INSERT INTO serviceProviders (name, phone, email, speciality, profileImage, rating, price, experience, reviews, serviceId) VALUES
        ('Jake Taylor', '555-1111', 'jake.taylor@example.com', 'Plumber', 'server/uploads/profiles/jake.jpg', 4.5, 100.00, 5, 50, 1),
        ('Emma Williams', '555-2222', 'emma.williams@example.com', 'Hair Stylist', 'server/uploads/profiles/emma.jpg', 4.7, 60.00, 4, 120, 2),
        ('Chris Evans', '555-3333', 'chris.evans@example.com', 'Mechanic', 'server/uploads/profiles/chris.jpg', 4.8, 150.00, 7, 75, 3),
        ('Olivia Green', '555-4444', 'olivia.green@example.com', 'Physiotherapist', 'server/uploads/profiles/olivia.jpg', 4.6, 80.00, 6, 60, 4),
        ('Daniel Harris', '555-5555', 'daniel.harris@example.com', 'Math Tutor', 'server/uploads/profiles/daniel.jpg', 4.9, 40.00, 3, 90, 5);`,

    // Schedules
    `INSERT INTO schedules (providerId, availableDate, startTime, endTime, status) VALUES
        (1, '2024-12-27', '09:00:00', '12:00:00', 'available'),
        (2, '2024-12-28', '10:00:00', '13:00:00', 'available'),
        (3, '2024-12-29', '14:00:00', '17:00:00', 'booked'),
        (4, '2024-12-30', '11:00:00', '14:00:00', 'available'),
        (5, '2024-12-31', '08:00:00', '11:00:00', 'booked');`,

    // Bookings
    `INSERT INTO bookings (userId, serviceId, providerId, bookingDate, status, totalPrice) VALUES
        (1, 1, 1, '2024-12-27 09:30:00', 'pending', 100.00),
        (2, 2, 2, '2024-12-28 10:30:00', 'confirmed', 50.00),
        (3, 3, 3, '2024-12-29 15:00:00', 'completed', 200.00),
        (4, 4, 4, '2024-12-30 11:30:00', 'cancelled', 75.00),
        (5, 5, 5, '2024-12-31 08:30:00', 'confirmed', 30.00);`,

    // Payments
    `INSERT INTO payments (bookingId, userId, paymentDate, amount, status, paymentMethod, serviceId, providerId) VALUES
        (1, 1, '2024-12-27 10:00:00', 100.00, 'paid', 'Credit Card', 1, 1),
        (2, 2, '2024-12-28 11:00:00', 50.00, 'paid', 'PayPal', 2, 2),
        (3, 3, '2024-12-29 16:00:00', 200.00, 'paid', 'Debit Card', 3, 3),
        (4, 4, '2024-12-30 12:00:00', 75.00, 'refunded', 'Bank Transfer', 4, 4),
        (5, 5, '2024-12-31 09:00:00', 30.00, 'paid', 'Credit Card', 5, 5);`,

    // Rating Reviews
    `INSERT INTO ratingReviews (bookingId, providerId, userId, rating, reviewText) VALUES
        (1, 1, 1, 4.5, 'Great plumbing work, very satisfied.'),
        (2, 2, 2, 4.7, 'Fantastic haircut, will return again!'),
        (3, 3, 3, 4.8, 'Excellent service, highly recommended.'),
        (4, 4, 4, 4.6, 'Good physiotherapy session, helped a lot.'),
        (5, 5, 5, 4.9, 'Best math tutor, helped me improve my grades!');`,

    // Task Photos
    `INSERT INTO taskPhotos (bookingId, providerId, photoType, photoUrl) VALUES
        (1, 1, 'Before', 'server/uploads/taskPhotos/plumbing_before.jpg'),
        (2, 2, 'After', 'server/uploads/taskPhotos/haircut_after.jpg'),
        (3, 3, 'Progress', 'server/uploads/taskPhotos/car_repair_progress.jpg'),
        (4, 4, 'Completed', 'server/uploads/taskPhotos/physio_completed.jpg'),
        (5, 5, 'Before', 'server/uploads/taskPhotos/tutoring_before.jpg');`
  ];

  insertData.forEach((query) => {
    db.run(query, function (err) {
      if (err) {
        console.error('Error inserting data:', err.message);
      } else {
        console.log('Data inserted successfully.');
      }
    });
  });
});
