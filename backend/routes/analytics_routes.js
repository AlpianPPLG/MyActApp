const express = require('express');
const router = express.Router();
const analyticsController = require('../controllers/analytics_controller');
const authMiddleware = require('../middleware/auth');

router.use(authMiddleware);

router.get('/mood-trend', analyticsController.getMoodTrend);
router.get('/category-distribution', analyticsController.getCategoryDistribution);
router.get('/heatmap', analyticsController.getActivityHeatmap);

module.exports = router;
