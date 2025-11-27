const db = require('../config/db');

exports.getAllCategories = async (req, res) => {
    const userId = req.user.id;
    try {
        const [rows] = await db.query('SELECT * FROM categories WHERE user_id = ? ORDER BY name ASC', [userId]);
        res.json({ success: true, data: rows });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.createCategory = async (req, res) => {
    const { name, icon, color } = req.body;
    const userId = req.user.id;

    if (!name) {
        return res.status(400).json({ success: false, message: 'Category name is required' });
    }

    try {
        const [result] = await db.query(
            'INSERT INTO categories (user_id, name, icon, color) VALUES (?, ?, ?, ?)',
            [userId, name, icon || 'category', color || '0xFF2196F3']
        );
        res.status(201).json({
            success: true,
            message: 'Category created successfully',
            data: { id: result.insertId, name, icon, color }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.updateCategory = async (req, res) => {
    const { id } = req.params;
    const { name, icon, color } = req.body;
    const userId = req.user.id;

    try {
        const [result] = await db.query(
            'UPDATE categories SET name = ?, icon = ?, color = ? WHERE id = ? AND user_id = ?',
            [name, icon, color, id, userId]
        );
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Category not found or unauthorized' });
        }
        res.json({ success: true, message: 'Category updated successfully' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.deleteCategory = async (req, res) => {
    const { id } = req.params;
    const userId = req.user.id;

    try {
        const [result] = await db.query('DELETE FROM categories WHERE id = ? AND user_id = ?', [id, userId]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Category not found or unauthorized' });
        }
        res.json({ success: true, message: 'Category deleted successfully' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};
