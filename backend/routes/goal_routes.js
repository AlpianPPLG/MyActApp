const express = require('express');
const router = express.Router();
const goalController = require('../controllers/goal_controller');
const authMiddleware = require('../middleware/auth');

router.use(authMiddleware);

router.post('/', goalController.createGoal);
router.get('/', goalController.getGoals);
router.delete('/:id', goalController.deleteGoal);

module.exports = router;
