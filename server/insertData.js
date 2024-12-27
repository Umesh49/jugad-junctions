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
         ('John Doe', 'john.doe@example.com', '555-1234', 'password123', 'uploads/profiles/face6.png'),
         ('Jane Smith', 'jane.smith@example.com', '555-5678', 'password456', 'uploads/profiles/face7.png'),
         ('Michael Johnson', 'michael.johnson@example.com', '555-8765', 'password789', 'uploads/profiles/face8.png'),
         ('Sarah Lee', 'sarah.lee@example.com', '555-4321', 'password101', 'uploads/profiles/face9.png'),
         ('David Brown', 'david.brown@example.com', '555-8769', 'password202', 'uploads/profiles/face10.png');`,

    // Addresses
    `INSERT INTO addresses (userId, street, city, state, postalCode, country) VALUES
        (1, '123 Elm Street', 'Springfield', 'IL', '62701', 'USA'),
        (2, '456 Oak Avenue', 'Chicago', 'IL', '60601', 'USA'),
        (3, '789 Pine Road', 'San Francisco', 'CA', '94105', 'USA'),
        (4, '101 Maple Drive', 'Los Angeles', 'CA', '90001', 'USA'),
        (5, '202 Birch Boulevard', 'New York', 'NY', '10001', 'USA');`,

    // Categories
    `INSERT INTO categories (name, description, icon) VALUES
        ('Home Services', 'Services for home repair and maintenance', 'uploads/categories/home.png'),
        ('Beauty', 'Beauty and wellness services', 'uploads/categories/beauty.png'),
        ('Automotive', 'Car repair and maintenance services', 'uploads/categories/automobile.png'),
        ('Health', 'Medical and health-related services', 'uploads/categories/health.png'),
        ('Education', 'Tutoring and educational services', 'uploads/categories/education.png');`,

    // Services
    `INSERT INTO services (categoryId, name, description, longDescription, price, imageUrl, duration, features) VALUES
     (1, 'Plumbing', 'Expert plumbing services', 'Detailed plumbing services including pipe repair, leakage fixing, and system maintenance.', 100.00, 'uploads/service/plumbing.png', 120, '["Leakage repair", "Pipe replacement", "System inspection"]'),
     (2, 'Haircut', 'Professional haircut and styling', 'Stylish and modern haircuts tailored to your preferences, delivered by experts.', 50.00, 'uploads/service/haircut.png', 45, '["Hair trimming", "Styling", "Hair wash"]'),
     (3, 'Car Repair', 'Car repairs for all models', 'Comprehensive car repair services including engine diagnostics, oil change, and part replacements.', 200.00, 'uploads/service/car-repair.png', 180, '["Engine repair", "Oil change", "Brake inspection"]'),
     (4, 'Physiotherapy', 'Rehabilitation services', 'Customized physiotherapy sessions to help recover from injuries and improve mobility.', 75.00, 'uploads/service/physiotherapy.png', 60, '["Joint pain relief", "Muscle therapy", "Mobility exercises"]'),
     (5, 'Math Tutoring', 'Private math tutoring', 'One-on-one math tutoring sessions tailored to help students excel in school.', 30.00, 'uploads/service/maths-tutor.png', 60, '["Algebra", "Geometry", "Calculus"]');
        `,

    // Service Providers
    `INSERT INTO serviceProviders (name, phone, email, speciality, profileImage, rating, price, experience, reviews, serviceId, averageRating, reviewCount) VALUES
          ('Jake Taylor', '555-1111', 'jake.taylor@example.com', 'Plumber', 'uploads/profiles/face1.png', 4.5, 100.00, 5, 50, 1, 4.5, 10),
          ('Emma Williams', '555-2222', 'emma.williams@example.com', 'Hair Stylist', 'uploads/profiles/face2.png', 4.7, 60.00, 4, 120, 2, 4.7, 15),
          ('Chris Evans', '555-3333', 'chris.evans@example.com', 'Mechanic', 'uploads/profiles/face3.png', 4.8, 150.00, 7, 75, 3, 4.8, 20),
          ('Olivia Green', '555-4444', 'olivia.green@example.com', 'Physiotherapist', 'uploads/profiles/face4.png', 4.6, 80.00, 6, 60, 4, 4.6, 12),
          ('Daniel Harris', '555-5555', 'daniel.harris@example.com', 'Math Tutor', 'uploads/profiles/face5.png', 4.9, 40.00, 3, 90, 5, 4.9, 18);`,

    // Schedules
    `INSERT INTO schedules (providerId, availableDate, slots) VALUES
         (1, '2024-12-27', '["true", "true", "true", "false", "false", "false", "false", "false", "false", "false", "false", "false"]'),
         (2, '2024-12-28', '["false", "false", "false", "true", "true", "true", "false", "false", "false", "false", "false", "false"]'),
         (3, '2024-12-29', '["true", "true", "false", "false", "false", "false", "false", "false", "false", "false", "false", "false"]'),
         (4, '2024-12-30', '["false", "false", "true", "true", "false", "false", "false", "false", "false", "false", "false", "false"]'),
         (5, '2024-12-31', '["true", "true", "true", "true", "true", "false", "false", "false", "false", "false", "false", "false"]');
    `,

    // Bookings
    `INSERT INTO bookings (userId, serviceId, providerId, bookingDate, status, totalPrice, time, addressId, scheduleId) VALUES
         (1, 1, 1, '2024-12-27 09:30:00', 'pending', 100.00, '09:30:00', 1, 1),
         (2, 2, 2, '2024-12-28 10:30:00', 'confirmed', 50.00, '10:30:00', 2, 2),
         (3, 3, 3, '2024-12-29 15:00:00', 'completed', 200.00, '15:00:00', 3, 3),
         (4, 4, 4, '2024-12-30 11:30:00', 'cancelled', 75.00, '11:30:00', 4, 4),
         (5, 5, 5, '2024-12-31 08:30:00', 'confirmed', 30.00, '08:30:00', 5, 5);
         `,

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
        (1, 1, 'Before', 'uploads/taskPhotos/plumbing_before.jpg'),
        (2, 2, 'After', 'uploads/taskPhotos/haircut_after.jpg'),
        (3, 3, 'Progress', 'uploads/taskPhotos/car_repair_progress.jpg'),
        (4, 4, 'Completed', 'uploads/taskPhotos/physio_completed.jpg'),
        (5, 5, 'Before', 'uploads/taskPhotos/tutoring_before.jpg');`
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
