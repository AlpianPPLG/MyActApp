const express = require('express');
const router = express.Router();
const tagController = require('../controllers/tag_controller');
const auth = require('../middleware/auth');

router.get('/', auth, tagController.getAllTags);
router.post('/', auth, tagController.createTag);
router.delete('/:id', auth, tagController.deleteTag);

module.exports = router;
