const express = require('express');
const router = express.Router();
const goalController = require('../controllers/goal_controller');
const auth = require('../middleware/auth');

router.get('/all', auth, goalController.getAllGoals);
router.post('/create', auth, goalController.createGoal);
router.delete('/:id', auth, goalController.deleteGoal);

module.exports = router;
