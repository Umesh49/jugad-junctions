const express = require('express');
const { runQuery, getRows } = require('../database');
const router = express.Router();

router.get('/categories', async (req, res) => {
  try {
    const categories = await getRows('SELECT * FROM categories');
    if (categories.length === 0) {
      return res.status(404).json({ message: 'No categories found' });
    }
    res.status(200).json(categories);
  } catch (err) {
    console.error('Error fetching categories:', err.stack);
    res.status(500).json({ message: 'Error fetching categories', error: err.message });
  }
});

// POST a new category
router.post('/categories', async (req, res) => {
  const { name, description, icon } = req.body;

  if (!name || !icon) {
    return res.status(400).json({ message: 'Name and icon are required' });
  }

  try {
    const result = await runQuery(
      'INSERT INTO categories (name, description, icon) VALUES (?, ?, ?)',
      [name, description || '', icon]
    );
    const newCategory = {
      categoryId: result.insertId,
      name,
      description: description || '',
      icon,
    };
    res.status(201).json(newCategory);
  } catch (err) {
    console.error('Error adding category:', err.stack);
    res.status(500).json({ message: 'Error adding category', error: err.message });
  }
});

// GET category by ID
router.get('/categories/:categoryId', async (req, res) => {
  const { categoryId } = req.params;

  // Validate categoryId
  if (isNaN(categoryId)) {
    return res.status(400).json({ message: 'Invalid category ID' });
  }

  try {
    const categoryQuery = 'SELECT * FROM categories WHERE categoryId = ?';
    const category = await getRows(categoryQuery, [categoryId]);

    if (category.length === 0) {
      return res.status(404).json({ message: 'Category not found' });
    }

    const servicesQuery = 'SELECT * FROM services WHERE categoryId = ?';
    const services = await getRows(servicesQuery, [categoryId]);

    res.status(200).json({ ...category[0], services: services.length ? services : 'No services available' });
  } catch (err) {
    console.error('Error fetching category:', err.stack);
    return res.status(500).json({ message: 'Error fetching category', error: err.message });
  }
});

module.exports = router;
