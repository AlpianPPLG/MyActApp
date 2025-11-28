const db = require('../config/db');

// Create Goal
exports.createGoal = async (req, res) => {
    const userId = req.user.id;
    const {
        title,
        category_id,
        target_count,
        target_duration_minutes,
        period_type, // daily, weekly, monthly
        start_date,
        end_date
    } = req.body;

    if (!title || !period_type) {
        return res.status(400).json({ success: false, message: 'Title and period type are required' });
    }

    try {
        const [result] = await db.query(
            `INSERT INTO goals 
            (user_id, category_id, title, target_count, target_duration_minutes, period_type, start_date, end_date) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
            [userId, category_id || null, title, target_count || 0, target_duration_minutes || 0, period_type, start_date || null, end_date || null]
        );

        res.status(201).json({ success: true, message: 'Goal created successfully', data: { id: result.insertId } });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// Get All Goals with Progress
exports.getGoals = async (req, res) => {
    const userId = req.user.id;

    try {
        // 1. Get Goals
        const [goals] = await db.query(
            `SELECT g.*, c.name as category_name, c.color as category_color, c.icon as category_icon 
             FROM goals g 
             LEFT JOIN categories c ON g.category_id = c.id 
             WHERE g.user_id = ? AND g.is_active = TRUE`,
            [userId]
        );

        // 2. Calculate Progress for each goal
        // This is a simplified calculation. For robust production use, this should be optimized.
        const goalsWithProgress = await Promise.all(goals.map(async (goal) => {
            let progressQuery = `SELECT COUNT(*) as count, SUM(duration_minutes) as duration FROM activities WHERE user_id = ?`;
            const params = [userId];

            // Filter by category if specified
            if (goal.category_id) {
                progressQuery += ` AND category_id = ?`;
                params.push(goal.category_id);
            }

            // Filter by period
            const now = new Date();
            let startDate, endDate;

            if (goal.period_type === 'daily') {
                startDate = new Date(now.setHours(0, 0, 0, 0));
                endDate = new Date(now.setHours(23, 59, 59, 999));
            } else if (goal.period_type === 'weekly') {
                const day = now.getDay();
                const diff = now.getDate() - day + (day === 0 ? -6 : 1); // adjust when day is sunday
                startDate = new Date(now.setDate(diff));
                startDate.setHours(0, 0, 0, 0);
                endDate = new Date(startDate);
                endDate.setDate(startDate.getDate() + 6);
                endDate.setHours(23, 59, 59, 999);
            } else if (goal.period_type === 'monthly') {
                startDate = new Date(now.getFullYear(), now.getMonth(), 1);
                endDate = new Date(now.getFullYear(), now.getMonth() + 1, 0, 23, 59, 59);
            }

            progressQuery += ` AND created_at BETWEEN ? AND ?`;
            params.push(startDate, endDate);

            const [progressResult] = await db.query(progressQuery, params);
            const currentCount = progressResult[0].count || 0;
            const currentDuration = progressResult[0].duration || 0;

            // Calculate percentage
            let progress = 0;
            if (goal.target_count > 0) {
                progress = Math.min(100, (currentCount / goal.target_count) * 100);
            } else if (goal.target_duration_minutes > 0) {
                progress = Math.min(100, (currentDuration / goal.target_duration_minutes) * 100);
            }

            return {
                ...goal,
                current_count: currentCount,
                current_duration: currentDuration,
                progress_percentage: progress
            };
        }));

        res.json({ success: true, data: goalsWithProgress });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// Delete Goal
exports.deleteGoal = async (req, res) => {
    const { id } = req.params;
    const userId = req.user.id;

    try {
        const [result] = await db.query('DELETE FROM goals WHERE id = ? AND user_id = ?', [id, userId]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Goal not found' });
        }
        res.json({ success: true, message: 'Goal deleted successfully' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};
