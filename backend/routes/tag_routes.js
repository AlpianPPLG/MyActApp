const express = require('express');
const router = express.Router();
const tagController = require('../controllers/tag_controller');
const auth = require('../middleware/auth');

router.get('/all', auth, tagController.getAllTags);
router.post('/create', auth, tagController.createTag);
router.delete('/:id', auth, tagController.deleteTag);

module.exports = router;
