const express = require('express');
const router = express.Router();
const activityController = require('../controllers/activity_controller');
const upload = require('../middleware/upload');
const auth = require('../middleware/auth');

router.get('/all', auth, activityController.getAllActivities);
router.post('/create', auth, activityController.createActivity);
router.put('/:id', auth, activityController.updateActivity);
router.delete('/:id', auth, activityController.deleteActivity);
router.post('/upload', auth, upload.single('image'), activityController.uploadImage);

module.exports = router;
