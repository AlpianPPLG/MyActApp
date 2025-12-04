const express = require('express');
const router = express.Router();
const activityController = require('../controllers/activity_controller');
const upload = require('../middleware/upload');
const auth = require('../middleware/auth');

router.get('/', auth, activityController.getAllActivities);
router.post('/', auth, activityController.createActivity);
router.put('/:id', auth, activityController.updateActivity);
router.delete('/:id', auth, activityController.deleteActivity);
router.post('/upload', auth, upload.single('image'), activityController.uploadImage);

module.exports = router;
