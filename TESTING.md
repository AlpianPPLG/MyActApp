# Database Testing Guide

## 🧪 Test Database Connection & Schema

File `backend/test-database.js` adalah comprehensive test suite untuk memastikan semua komponen database berfungsi dengan baik.

## 📋 What It Tests

### 1. **Environment Variables** ✅
- DB_HOST
- DB_USER
- DB_PASSWORD
- DB_NAME
- PORT
- JWT_SECRET

### 2. **Database Connection** ✅
- Connect to MySQL server
- Database exists
- Can select database

### 3. **Database Schema** ✅
- All 7 tables exist:
  - users
  - categories
  - activities
  - activity_images
  - tags
  - activity_tags
  - goals
- Correct column structure
- Required fields present

### 4. **User Operations** ✅
- Create user with hashed password
- Retrieve user
- Password hashing verification
- Email uniqueness constraint
- Username uniqueness constraint

### 5. **Category Operations** ✅
- Create category
- Retrieve category
- Category belongs to user

### 6. **Tag Operations** ✅
- Create tag
- Tag uniqueness per user

### 7. **Activity Operations** ✅
- Create activity
- Link activity to tag (many-to-many)
- Add activity image
- Retrieve activity with all relations (JOINs)

### 8. **Goal Operations** ✅
- Create goal
- Link to category

### 9. **Cascade Deletes** ✅
- Delete user cascades to all related data

## 🚀 How to Run

### Prerequisites
Make sure:
1. MySQL is running
2. Database `my_activity_db` exists
3. `.env` file is configured
4. Dependencies are installed

### Run Test
```bash
cd backend
npm test
```

Or directly:
```bash
node test-database.js
```

## 📊 Expected Output

```
╔═══════════════════════════════════════════════════════╗
║     MY ACTIVITY APP - DATABASE TEST SUITE            ║
╚═══════════════════════════════════════════════════════╝

━━━ Testing Environment Variables ━━━

✓ DB_HOST is set
✓ DB_USER is set
✓ DB_NAME is set
✓ PORT is set
⚠ JWT_SECRET not set, using default (not recommended for production)

━━━ Testing Database Connection ━━━

✓ Connect to MySQL server
✓ Database exists
✓ Select database

━━━ Testing Database Schema ━━━

✓ Table 'users' exists
✓ Table 'categories' exists
✓ Table 'activities' exists
✓ Table 'activity_images' exists
✓ Table 'tags' exists
✓ Table 'activity_tags' exists
✓ Table 'goals' exists
✓ Users table has correct columns
✓ Activities table has correct columns

━━━ Testing User Operations ━━━

✓ Create user with hashed password
✓ Retrieve created user
✓ Password is hashed correctly
✓ Email is unique
✓ Username is unique

━━━ Testing Category Operations ━━━

✓ Create category
✓ Retrieve category
✓ Category belongs to user

━━━ Testing Tag Operations ━━━

✓ Create tag
✓ Tag is unique per user

━━━ Testing Activity Operations ━━━

✓ Create activity
✓ Link activity to tag
✓ Add activity image
✓ Retrieve activity with relations

━━━ Testing Goal Operations ━━━

✓ Create goal

━━━ Testing Cascade Deletes ━━━

✓ Delete user cascades to categories

━━━ Test Results ━━━

Total Tests:  30
✓ Passed:     30
✓ Failed:     0

Success Rate: 100.0%

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ALL TESTS PASSED! Database is ready to use! 🎉
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## ❌ If Tests Fail

### Common Issues:

1. **Database Connection Failed**
   ```
   ✗ Connect to MySQL server: connect ECONNREFUSED
   ```
   **Solution:** 
   - Check MySQL is running
   - Verify DB_HOST, DB_USER, DB_PASSWORD in `.env`

2. **Database Does Not Exist**
   ```
   ✗ Database exists: Database does not exist
   ```
   **Solution:**
   ```bash
   mysql -u root -p
   CREATE DATABASE my_activity_db;
   ```

3. **Table Not Found**
   ```
   ✗ Table 'users' exists: Table users not found
   ```
   **Solution:**
   ```bash
   mysql -u root -p my_activity_db < sql/schema.sql
   ```

4. **Missing Columns**
   ```
   ✗ Users table has correct columns: Missing columns: password
   ```
   **Solution:** Re-import schema.sql

## 🔧 Troubleshooting

### Reset Database
If you need to start fresh:

```bash
mysql -u root -p
DROP DATABASE my_activity_db;
CREATE DATABASE my_activity_db;
USE my_activity_db;
source D:/Development/MyActApp/backend/sql/schema.sql;
exit
```

Then run test again:
```bash
npm test
```

## 📝 Test Coverage

The test suite covers:
- ✅ 30+ individual tests
- ✅ All 7 database tables
- ✅ CRUD operations
- ✅ Relationships (foreign keys)
- ✅ Constraints (unique, not null)
- ✅ Cascade deletes
- ✅ Password hashing
- ✅ Data integrity

## 🎯 Use Cases

### Before Development
Run test to ensure database is set up correctly:
```bash
npm test
```

### After Schema Changes
Verify schema changes didn't break anything:
```bash
npm test
```

### CI/CD Pipeline
Add to your CI/CD:
```yaml
- name: Test Database
  run: |
    cd backend
    npm test
```

### Debugging
If backend isn't working, run test to identify issues:
```bash
npm test
```

## 📊 Exit Codes

- `0` - All tests passed ✅
- `1` - Some tests failed ❌

## 🔒 Security Notes

The test:
- ✅ Verifies password hashing works
- ✅ Checks unique constraints
- ✅ Tests cascade deletes
- ✅ Validates foreign key relationships
- ✅ Confirms environment variables

## 🎉 Success Criteria

All tests should pass before:
- Starting development
- Deploying to production
- Making schema changes
- Onboarding new developers

---

**Happy Testing! 🧪**
