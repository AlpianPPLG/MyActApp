const db = require('../config/db');

// Get Mood Trend (Last 30 Days)
exports.getMoodTrend = async (req, res) => {
    const userId = req.user.id;
    try {
        const [rows] = await db.query(`
            SELECT 
                DATE(created_at) as date, 
                AVG(mood_score) as avg_mood 
            FROM activities 
            WHERE user_id = ? 
              AND created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
              AND mood_score IS NOT NULL
            GROUP BY DATE(created_at)
            ORDER BY date ASC
        `, [userId]);

        res.json({ success: true, data: rows });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// Get Category Distribution
exports.getCategoryDistribution = async (req, res) => {
    const userId = req.user.id;
    try {
        const [rows] = await db.query(`
            SELECT 
                c.name, 
                c.color, 
                COUNT(a.id) as count, 
                SUM(a.duration_minutes) as total_duration 
            FROM activities a 
            JOIN categories c ON a.category_id = c.id 
            WHERE a.user_id = ? 
            GROUP BY c.id, c.name, c.color
        `, [userId]);

        res.json({ success: true, data: rows });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// Get Activity Heatmap (Last Year)
exports.getActivityHeatmap = async (req, res) => {
    const userId = req.user.id;
    try {
        const [rows] = await db.query(`
            SELECT 
                DATE(created_at) as date, 
                COUNT(id) as count 
            FROM activities 
            WHERE user_id = ? 
              AND created_at >= DATE_SUB(NOW(), INTERVAL 1 YEAR)
            GROUP BY DATE(created_at)
        `, [userId]);

        res.json({ success: true, data: rows });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};
