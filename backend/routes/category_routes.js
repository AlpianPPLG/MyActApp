const express = require('express');
const router = express.Router();
const categoryController = require('../controllers/category_controller');
const auth = require('../middleware/auth');

router.get('/', auth, categoryController.getAllCategories);
router.post('/', auth, categoryController.createCategory);
router.put('/:id', auth, categoryController.updateCategory);
router.delete('/:id', auth, categoryController.deleteCategory);

module.exports = router;
