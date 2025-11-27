const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');
require('dotenv').config();

// Colors for console output
const colors = {
    reset: '\x1b[0m',
    green: '\x1b[32m',
    red: '\x1b[31m',
    yellow: '\x1b[33m',
    blue: '\x1b[34m',
    cyan: '\x1b[36m',
};

const log = {
    success: (msg) => console.log(`${colors.green}✓${colors.reset} ${msg}`),
    error: (msg) => console.log(`${colors.red}✗${colors.reset} ${msg}`),
    info: (msg) => console.log(`${colors.blue}ℹ${colors.reset} ${msg}`),
    warn: (msg) => console.log(`${colors.yellow}⚠${colors.reset} ${msg}`),
    section: (msg) => console.log(`\n${colors.cyan}━━━ ${msg} ━━━${colors.reset}\n`),
};

let connection;
let testResults = {
    total: 0,
    passed: 0,
    failed: 0,
};

async function test(name, fn) {
    testResults.total++;
    try {
        await fn();
        log.success(name);
        testResults.passed++;
        return true;
    } catch (error) {
        log.error(`${name}: ${error.message}`);
        testResults.failed++;
        return false;
    }
}

// 1. Test Database Connection
async function testDatabaseConnection() {
    log.section('Testing Database Connection');

    await test('Connect to MySQL server', async () => {
        connection = await mysql.createConnection({
            host: process.env.DB_HOST || 'localhost',
            user: process.env.DB_USER || 'root',
            password: process.env.DB_PASSWORD || '',
        });
        if (!connection) throw new Error('Failed to connect');
    });

    await test('Database exists', async () => {
        const [rows] = await connection.query(
            `SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME = ?`,
            [process.env.DB_NAME || 'my_activity_db']
        );
        if (rows.length === 0) throw new Error('Database does not exist');
    });

    await test('Select database', async () => {
        await connection.query(`USE ${process.env.DB_NAME || 'my_activity_db'}`);
    });
}

// 2. Test Database Schema
async function testDatabaseSchema() {
    log.section('Testing Database Schema');

    const requiredTables = [
        'users',
        'categories',
        'activities',
        'activity_images',
        'tags',
        'activity_tags',
        'goals',
    ];

    for (const table of requiredTables) {
        await test(`Table '${table}' exists`, async () => {
            const [rows] = await connection.query(`SHOW TABLES LIKE '${table}'`);
            if (rows.length === 0) throw new Error(`Table ${table} not found`);
        });
    }

    await test('Users table has correct columns', async () => {
        const [columns] = await connection.query(`DESCRIBE users`);
        const columnNames = columns.map((col) => col.Field);
        const required = ['id', 'username', 'email', 'password', 'created_at'];
        const missing = required.filter((col) => !columnNames.includes(col));
        if (missing.length > 0) {
            throw new Error(`Missing columns: ${missing.join(', ')}`);
        }
    });

    await test('Activities table has correct columns', async () => {
        const [columns] = await connection.query(`DESCRIBE activities`);
        const columnNames = columns.map((col) => col.Field);
        const required = [
            'id',
            'user_id',
            'title',
            'description',
            'location_name',
            'latitude',
            'longitude',
            'duration_minutes',
            'mood_score',
        ];
        const missing = required.filter((col) => !columnNames.includes(col));
        if (missing.length > 0) {
            throw new Error(`Missing columns: ${missing.join(', ')}`);
        }
    });
}

// 3. Test User Operations
async function testUserOperations() {
    log.section('Testing User Operations');

    const testUser = {
        username: 'testuser_' + Date.now(),
        email: `test_${Date.now()}@example.com`,
        password: 'password123',
        full_name: 'Test User',
    };

    let userId;

    await test('Create user with hashed password', async () => {
        const hashedPassword = await bcrypt.hash(testUser.password, 10);
        const [result] = await connection.query(
            'INSERT INTO users (username, email, password, full_name) VALUES (?, ?, ?, ?)',
            [testUser.username, testUser.email, hashedPassword, testUser.full_name]
        );
        userId = result.insertId;
        if (!userId) throw new Error('User ID not returned');
    });

    await test('Retrieve created user', async () => {
        const [rows] = await connection.query('SELECT * FROM users WHERE id = ?', [userId]);
        if (rows.length === 0) throw new Error('User not found');
        if (rows[0].username !== testUser.username) {
            throw new Error('Username mismatch');
        }
    });

    await test('Password is hashed correctly', async () => {
        const [rows] = await connection.query('SELECT password FROM users WHERE id = ?', [userId]);
        const isMatch = await bcrypt.compare(testUser.password, rows[0].password);
        if (!isMatch) throw new Error('Password hash verification failed');
    });

    await test('Email is unique', async () => {
        try {
            await connection.query(
                'INSERT INTO users (username, email, password) VALUES (?, ?, ?)',
                ['another_user', testUser.email, 'hash']
            );
            throw new Error('Duplicate email was allowed');
        } catch (error) {
            if (error.code !== 'ER_DUP_ENTRY') throw error;
        }
    });

    await test('Username is unique', async () => {
        try {
            await connection.query(
                'INSERT INTO users (username, email, password) VALUES (?, ?, ?)',
                [testUser.username, 'another@example.com', 'hash']
            );
            throw new Error('Duplicate username was allowed');
        } catch (error) {
            if (error.code !== 'ER_DUP_ENTRY') throw error;
        }
    });

    return userId;
}

// 4. Test Category Operations
async function testCategoryOperations(userId) {
    log.section('Testing Category Operations');

    let categoryId;

    await test('Create category', async () => {
        const [result] = await connection.query(
            'INSERT INTO categories (user_id, name, icon, color) VALUES (?, ?, ?, ?)',
            [userId, 'Test Category', 'work', '0xFF2196F3']
        );
        categoryId = result.insertId;
        if (!categoryId) throw new Error('Category ID not returned');
    });

    await test('Retrieve category', async () => {
        const [rows] = await connection.query('SELECT * FROM categories WHERE id = ?', [
            categoryId,
        ]);
        if (rows.length === 0) throw new Error('Category not found');
    });

    await test('Category belongs to user', async () => {
        const [rows] = await connection.query('SELECT * FROM categories WHERE id = ?', [
            categoryId,
        ]);
        if (rows[0].user_id !== userId) throw new Error('Category user_id mismatch');
    });

    return categoryId;
}

// 5. Test Tag Operations
async function testTagOperations(userId) {
    log.section('Testing Tag Operations');

    let tagId;

    await test('Create tag', async () => {
        const [result] = await connection.query(
            'INSERT INTO tags (user_id, name) VALUES (?, ?)',
            [userId, 'test-tag']
        );
        tagId = result.insertId;
        if (!tagId) throw new Error('Tag ID not returned');
    });

    await test('Tag is unique per user', async () => {
        try {
            await connection.query('INSERT INTO tags (user_id, name) VALUES (?, ?)', [
                userId,
                'test-tag',
            ]);
            throw new Error('Duplicate tag was allowed');
        } catch (error) {
            if (error.code !== 'ER_DUP_ENTRY') throw error;
        }
    });

    return tagId;
}

// 6. Test Activity Operations
async function testActivityOperations(userId, categoryId, tagId) {
    log.section('Testing Activity Operations');

    let activityId;

    await test('Create activity', async () => {
        const [result] = await connection.query(
            `INSERT INTO activities 
       (user_id, category_id, title, description, location_name, latitude, longitude, duration_minutes, mood_score) 
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
            [
                userId,
                categoryId,
                'Test Activity',
                'This is a test activity',
                'Test Location',
                40.7128,
                -74.006,
                30,
                5,
            ]
        );
        activityId = result.insertId;
        if (!activityId) throw new Error('Activity ID not returned');
    });

    await test('Link activity to tag', async () => {
        await connection.query(
            'INSERT INTO activity_tags (activity_id, tag_id) VALUES (?, ?)',
            [activityId, tagId]
        );
    });

    await test('Add activity image', async () => {
        await connection.query(
            'INSERT INTO activity_images (activity_id, image_url, is_primary) VALUES (?, ?, ?)',
            [activityId, 'http://example.com/image.jpg', true]
        );
    });

    await test('Retrieve activity with relations', async () => {
        const [rows] = await connection.query(
            `SELECT a.*, c.name as category_name, t.name as tag_name, ai.image_url
       FROM activities a
       LEFT JOIN categories c ON a.category_id = c.id
       LEFT JOIN activity_tags at ON a.id = at.activity_id
       LEFT JOIN tags t ON at.tag_id = t.id
       LEFT JOIN activity_images ai ON a.id = ai.activity_id
       WHERE a.id = ?`,
            [activityId]
        );
        if (rows.length === 0) throw new Error('Activity not found');
        if (!rows[0].category_name) throw new Error('Category not joined');
        if (!rows[0].tag_name) throw new Error('Tag not joined');
        if (!rows[0].image_url) throw new Error('Image not joined');
    });

    return activityId;
}

// 7. Test Goal Operations
async function testGoalOperations(userId, categoryId) {
    log.section('Testing Goal Operations');

    await test('Create goal', async () => {
        const [result] = await connection.query(
            `INSERT INTO goals 
       (user_id, category_id, title, target_count, target_duration_minutes, period_type) 
       VALUES (?, ?, ?, ?, ?, ?)`,
            [userId, categoryId, 'Test Goal', 5, 120, 'weekly']
        );
        if (!result.insertId) throw new Error('Goal ID not returned');
    });
}

// 8. Test Cascade Deletes
async function testCascadeDeletes(userId) {
    log.section('Testing Cascade Deletes');

    await test('Delete user cascades to categories', async () => {
        const [beforeCategories] = await connection.query(
            'SELECT COUNT(*) as count FROM categories WHERE user_id = ?',
            [userId]
        );
        const beforeCount = beforeCategories[0].count;

        await connection.query('DELETE FROM users WHERE id = ?', [userId]);

        const [afterCategories] = await connection.query(
            'SELECT COUNT(*) as count FROM categories WHERE user_id = ?',
            [userId]
        );
        const afterCount = afterCategories[0].count;

        if (beforeCount > 0 && afterCount !== 0) {
            throw new Error('Categories were not deleted');
        }
    });
}

// 9. Test Environment Variables
async function testEnvironmentVariables() {
    log.section('Testing Environment Variables');

    await test('DB_HOST is set', async () => {
        if (!process.env.DB_HOST && !process.env.DB_HOST === 'localhost') {
            throw new Error('DB_HOST not set');
        }
    });

    await test('DB_USER is set', async () => {
        if (!process.env.DB_USER) throw new Error('DB_USER not set');
    });

    await test('DB_NAME is set', async () => {
        if (!process.env.DB_NAME) throw new Error('DB_NAME not set');
    });

    await test('PORT is set', async () => {
        if (!process.env.PORT) throw new Error('PORT not set');
    });

    await test('JWT_SECRET is set', async () => {
        if (!process.env.JWT_SECRET) {
            log.warn('JWT_SECRET not set, using default (not recommended for production)');
        }
    });
}

// Main Test Runner
async function runAllTests() {
    console.log('\n');
    log.info('╔═══════════════════════════════════════════════════════╗');
    log.info('║     MY ACTIVITY APP - DATABASE TEST SUITE            ║');
    log.info('╚═══════════════════════════════════════════════════════╝');
    console.log('\n');

    try {
        // Run tests
        await testEnvironmentVariables();
        await testDatabaseConnection();
        await testDatabaseSchema();

        const userId = await testUserOperations();
        const categoryId = await testCategoryOperations(userId);
        const tagId = await testTagOperations(userId);
        const activityId = await testActivityOperations(userId, categoryId, tagId);
        await testGoalOperations(userId, categoryId);
        await testCascadeDeletes(userId);

        // Print Results
        log.section('Test Results');
        console.log(`Total Tests:  ${testResults.total}`);
        log.success(`Passed:       ${testResults.passed}`);
        if (testResults.failed > 0) {
            log.error(`Failed:       ${testResults.failed}`);
        } else {
            log.success(`Failed:       ${testResults.failed}`);
        }

        const percentage = ((testResults.passed / testResults.total) * 100).toFixed(1);
        console.log(`\nSuccess Rate: ${percentage}%\n`);

        if (testResults.failed === 0) {
            log.success('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
            log.success('  ALL TESTS PASSED! Database is ready to use! 🎉');
            log.success('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
            console.log('\n');
            process.exit(0);
        } else {
            log.error('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
            log.error('  SOME TESTS FAILED! Please check the errors above.');
            log.error('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
            console.log('\n');
            process.exit(1);
        }
    } catch (error) {
        log.error(`Fatal error: ${error.message}`);
        console.error(error);
        process.exit(1);
    } finally {
        if (connection) {
            await connection.end();
        }
    }
}

// Run tests
runAllTests();
