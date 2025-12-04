const db = require('../config/db');

// Helper to format activity with tags and images
const formatActivities = (rows) => {
    const activities = {};

    rows.forEach(row => {
        if (!activities[row.id]) {
            activities[row.id] = {
                id: row.id,
                title: row.title,
                description: row.description,
                category: row.category_id ? {
                    id: row.category_id,
                    user_id: row.category_user_id,
                    name: row.category_name,
                    color: row.category_color,
                    icon: row.category_icon,
                    created_at: row.category_created_at
                } : null,
                location: {
                    name: row.location_name,
                    lat: row.latitude,
                    lng: row.longitude
                },
                metrics: {
                    duration: row.duration_minutes,
                    mood: row.mood_score
                },
                created_at: row.created_at,
                updated_at: row.updated_at,
                tags: [],
                images: []
            };
        }

        // Add Tag if exists and not duplicate
        if (row.tag_id) {
            const tagExists = activities[row.id].tags.find(t => t.id === row.tag_id);
            if (!tagExists) {
                activities[row.id].tags.push({
                    id: row.tag_id,
                    user_id: row.tag_user_id,
                    name: row.tag_name,
                    created_at: row.tag_created_at
                });
            }
        }

        // Add Image if exists and not duplicate
        if (row.image_id) {
            const imageExists = activities[row.id].images.find(i => i.id === row.image_id);
            if (!imageExists) {
                activities[row.id].images.push({
                    id: row.image_id,
                    activity_id: row.id,
                    url: row.image_url,
                    is_primary: row.is_primary,
                    created_at: row.image_created_at
                });
            }
        }
    });

    return Object.values(activities);
};

exports.getAllActivities = async (req, res) => {
    const userId = req.user.id;
    const {
        page = 1,
        limit = 10,
        search,
        category_id,
        mood_score,
        start_date,
        end_date,
        tags // comma separated tag IDs
    } = req.query;

    const offset = (page - 1) * limit;

    try {
        let query = `
      SELECT 
        a.*, 
        c.name as category_name, c.color as category_color, c.icon as category_icon,
        c.user_id as category_user_id, c.created_at as category_created_at,
        t.id as tag_id, t.name as tag_name,
        t.user_id as tag_user_id, t.created_at as tag_created_at,
        ai.id as image_id, ai.image_url, ai.is_primary, ai.created_at as image_created_at
      FROM activities a
      LEFT JOIN categories c ON a.category_id = c.id
      LEFT JOIN activity_tags at ON a.id = at.activity_id
      LEFT JOIN tags t ON at.tag_id = t.id
      LEFT JOIN activity_images ai ON a.id = ai.activity_id
      WHERE a.user_id = ?
    `;

        const params = [userId];

        // Search
        if (search) {
            query += ` AND (a.title LIKE ? OR a.description LIKE ?)`;
            params.push(`%${search}%`, `%${search}%`);
        }

        // Filters
        if (category_id) {
            query += ` AND a.category_id = ?`;
            params.push(category_id);
        }

        if (mood_score) {
            query += ` AND a.mood_score = ?`;
            params.push(mood_score);
        }

        if (start_date) {
            query += ` AND a.created_at >= ?`;
            params.push(start_date);
        }

        if (end_date) {
            query += ` AND a.created_at <= ?`;
            params.push(end_date);
        }

        // Tag Filter (Complex because of Join)
        // This simple approach filters rows, but might exclude other tags of the same activity.
        // For correct filtering while keeping all tags, we usually filter IDs first.
        if (tags) {
            const tagIds = tags.split(',').map(id => parseInt(id));
            if (tagIds.length > 0) {
                // Subquery to find activity IDs that have ALL/ANY of the tags
                // Here we use IN, so it matches if it has at least one of the tags
                query += ` AND a.id IN (SELECT activity_id FROM activity_tags WHERE tag_id IN (?))`;
                params.push(tagIds);
            }
        }

        // Pagination (Applied to the main activity list, not the joined rows)
        // We need to get the IDs first to paginate correctly with joins
        const countQuery = `SELECT COUNT(DISTINCT a.id) as total FROM activities a WHERE a.user_id = ? ${query.substring(query.indexOf('AND', query.indexOf('WHERE')) + 3 || query.length)}`;
        // Note: The substring logic above is a bit risky for string manipulation. 
        // Better approach: Build the WHERE clause separately.
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }

    // RE-IMPLEMENTATION WITH CLEANER LOGIC
    try {
        let whereClause = 'WHERE a.user_id = ?';
        const params = [userId];

        if (search) {
            whereClause += ` AND (a.title LIKE ? OR a.description LIKE ?)`;
            params.push(`%${search}%`, `%${search}%`);
        }
        if (category_id) {
            whereClause += ` AND a.category_id = ?`;
            params.push(category_id);
        }
        if (mood_score) {
            whereClause += ` AND a.mood_score = ?`;
            params.push(mood_score);
        }
        if (start_date) {
            whereClause += ` AND a.created_at >= ?`;
            params.push(start_date);
        }
        if (end_date) {
            whereClause += ` AND a.created_at <= ?`;
            params.push(end_date + ' 23:59:59'); // Include the whole end day
        }
        if (tags) {
            const tagIds = tags.split(',');
            whereClause += ` AND a.id IN (SELECT activity_id FROM activity_tags WHERE tag_id IN (?))`;
            params.push(tagIds);
        }

        // 1. Get Total Count
        const [countResult] = await db.query(
            `SELECT COUNT(*) as total FROM activities a ${whereClause}`,
            params
        );
        const total = countResult[0].total;

        // 2. Get Paginated IDs
        const [idRows] = await db.query(
            `SELECT a.id FROM activities a ${whereClause} ORDER BY a.created_at DESC LIMIT ? OFFSET ?`,
            [...params, parseInt(limit), parseInt(offset)]
        );

        if (idRows.length === 0) {
            return res.json({
                success: true,
                data: [],
                pagination: {
                    page: parseInt(page),
                    limit: parseInt(limit),
                    total,
                    pages: Math.ceil(total / limit)
                }
            });
        }

        const activityIds = idRows.map(row => row.id);

        // 3. Get Full Data for these IDs
        const query = `
            SELECT 
                a.*, 
                c.name as category_name, c.color as category_color, c.icon as category_icon,
                c.user_id as category_user_id, c.created_at as category_created_at,
                t.id as tag_id, t.name as tag_name,
                t.user_id as tag_user_id, t.created_at as tag_created_at,
                ai.id as image_id, ai.image_url, ai.is_primary, ai.created_at as image_created_at
            FROM activities a
            LEFT JOIN categories c ON a.category_id = c.id
            LEFT JOIN activity_tags at ON a.id = at.activity_id
            LEFT JOIN tags t ON at.tag_id = t.id
            LEFT JOIN activity_images ai ON a.id = ai.activity_id
            WHERE a.id IN (?)
            ORDER BY a.created_at DESC
        `;

        const [rows] = await db.query(query, [activityIds]);
        const activities = formatActivities(rows);

        res.json({
            success: true,
            data: activities,
            pagination: {
                page: parseInt(page),
                limit: parseInt(limit),
                total,
                pages: Math.ceil(total / limit)
            }
        });

    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.createActivity = async (req, res) => {
    const {
        title, description, category_id,
        location_name, latitude, longitude,
        duration_minutes, mood_score,
        tags, images // images is array of URLs
    } = req.body;

    const userId = req.user.id;

    if (!title) {
        return res.status(400).json({ success: false, message: 'Title is required' });
    }

    const connection = await db.getConnection();
    try {
        await connection.beginTransaction();

        // Insert Activity
        const [result] = await connection.query(
            `INSERT INTO activities 
       (user_id, category_id, title, description, location_name, latitude, longitude, duration_minutes, mood_score) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
            [userId, category_id || null, title, description, location_name, latitude, longitude, duration_minutes || 0, mood_score || null]
        );

        const activityId = result.insertId;

        // Insert Tags
        if (tags && Array.isArray(tags) && tags.length > 0) {
            const [userTags] = await connection.query('SELECT id FROM tags WHERE user_id = ? AND id IN (?)', [userId, tags]);
            const validTagIds = userTags.map(t => t.id);

            if (validTagIds.length > 0) {
                const tagValues = validTagIds.map(tagId => [activityId, tagId]);
                await connection.query(
                    'INSERT INTO activity_tags (activity_id, tag_id) VALUES ?',
                    [tagValues]
                );
            }
        }

        // Insert Images
        if (images && Array.isArray(images) && images.length > 0) {
            const imageValues = images.map((url, index) => [activityId, url, index === 0]); // First image is primary
            await connection.query(
                'INSERT INTO activity_images (activity_id, image_url, is_primary) VALUES ?',
                [imageValues]
            );
        }

        await connection.commit();
        res.status(201).json({ success: true, message: 'Activity created successfully', data: { id: activityId } });
    } catch (error) {
        await connection.rollback();
        res.status(500).json({ success: false, message: error.message });
    } finally {
        connection.release();
    }
};

exports.updateActivity = async (req, res) => {
    const { id } = req.params;
    const {
        title, description, category_id,
        location_name, latitude, longitude,
        duration_minutes, mood_score,
        tags, images
    } = req.body;

    const userId = req.user.id;

    const connection = await db.getConnection();
    try {
        await connection.beginTransaction();

        const [check] = await connection.query('SELECT id FROM activities WHERE id = ? AND user_id = ?', [id, userId]);
        if (check.length === 0) {
            await connection.rollback();
            return res.status(404).json({ success: false, message: 'Activity not found or unauthorized' });
        }

        // Update Activity
        await connection.query(
            `UPDATE activities SET 
       title = ?, description = ?, category_id = ?, 
       location_name = ?, latitude = ?, longitude = ?, 
       duration_minutes = ?, mood_score = ? 
       WHERE id = ?`,
            [title, description, category_id || null, location_name, latitude, longitude, duration_minutes, mood_score, id]
        );

        // Update Tags
        if (tags && Array.isArray(tags)) {
            await connection.query('DELETE FROM activity_tags WHERE activity_id = ?', [id]);
            if (tags.length > 0) {
                const [userTags] = await connection.query('SELECT id FROM tags WHERE user_id = ? AND id IN (?)', [userId, tags]);
                const validTagIds = userTags.map(t => t.id);
                if (validTagIds.length > 0) {
                    const tagValues = validTagIds.map(tagId => [id, tagId]);
                    await connection.query('INSERT INTO activity_tags (activity_id, tag_id) VALUES ?', [tagValues]);
                }
            }
        }

        // Update Images (Replace all for simplicity, or could implement add/remove logic)
        if (images && Array.isArray(images)) {
            await connection.query('DELETE FROM activity_images WHERE activity_id = ?', [id]);
            if (images.length > 0) {
                const imageValues = images.map((url, index) => [id, url, index === 0]);
                await connection.query('INSERT INTO activity_images (activity_id, image_url, is_primary) VALUES ?', [imageValues]);
            }
        }

        await connection.commit();
        res.json({ success: true, message: 'Activity updated successfully' });
    } catch (error) {
        await connection.rollback();
        res.status(500).json({ success: false, message: error.message });
    } finally {
        connection.release();
    }
};

exports.deleteActivity = async (req, res) => {
    const { id } = req.params;
    const userId = req.user.id;

    try {
        const [result] = await db.query('DELETE FROM activities WHERE id = ? AND user_id = ?', [id, userId]);
        if (result.affectedRows === 0) {
            return res.status(404).json({ success: false, message: 'Activity not found or unauthorized' });
        }
        res.json({ success: true, message: 'Activity deleted successfully' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

exports.uploadImage = (req, res) => {
    if (!req.file) {
        return res.status(400).json({ success: false, message: 'No file uploaded' });
    }
    const baseUrl = process.env.BASE_URL || 'http://localhost:3000';
    const imageUrl = `${baseUrl}/uploads/${req.file.filename}`;
    res.json({ success: true, message: 'Image uploaded successfully', data: { imageUrl } });
};
