const db = require('../config/db');

exports.getAllTags = async (req, res) => {
    const userId = req.user.id;
    try {
        const [rows] = await db.query('SELECT * FROM tags WHERE user_id = ? ORDER BY name ASC', [userId]);
        res.json({ success: true, data: rows });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.createTag = async (req, res) => {
    const { name } = req.body;
    const userId = req.user.id;

    if (!name) {
        return res.status(400).json({ success: false, message: 'Tag name is required' });
    }

    try {
        const [result] = await db.query('INSERT INTO tags (user_id, name) VALUES (?, ?)', [userId, name]);
        res.status(201).json({
            success: true,
            message: 'Tag created successfully',
            data: { id: result.insertId, name }
        });
    } catch (error) {
        if (error.code === 'ER_DUP_ENTRY') {
            return res.status(400).json({ success: false, message: 'Tag already exists' });
        }
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteTag = async (req, res) => {
    const { id } = req.params;
    const userId = req.user.id;

    try {
        const [result] = await db.query('DELETE FROM tags WHERE id = ? AND user_id = ?', [id, userId]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Tag not found or unauthorized' });
        }
        res.json({ success: true, message: 'Tag deleted successfully' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};
