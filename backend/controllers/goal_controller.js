const db = require('../config/db');

exports.getAllGoals = async (req, res) => {
    const userId = req.user.id;
    try {
        const query = `
      SELECT g.*, c.name as category_name, c.color as category_color 
      FROM goals g
      LEFT JOIN categories c ON g.category_id = c.id
      WHERE g.user_id = ?
      ORDER BY g.created_at DESC
    `;
        const [rows] = await db.query(query, [userId]);
        res.json({ success: true, data: rows });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.createGoal = async (req, res) => {
    const { title, category_id, target_count, target_duration_minutes, period_type, start_date, end_date } = req.body;
    const userId = req.user.id;

    if (!title) {
        return res.status(400).json({ success: false, message: 'Goal title is required' });
    }

    try {
        const [result] = await db.query(
            `INSERT INTO goals (user_id, category_id, title, target_count, target_duration_minutes, period_type, start_date, end_date) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
            [userId, category_id || null, title, target_count || 0, target_duration_minutes || 0, period_type || 'weekly', start_date, end_date]
        );
        res.status(201).json({
            success: true,
            message: 'Goal created successfully',
            data: { id: result.insertId, title }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteGoal = async (req, res) => {
    const { id } = req.params;
    const userId = req.user.id;

    try {
        const [result] = await db.query('DELETE FROM goals WHERE id = ? AND user_id = ?', [id, userId]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Goal not found or unauthorized' });
        }
        res.json({ success: true, message: 'Goal deleted successfully' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};
