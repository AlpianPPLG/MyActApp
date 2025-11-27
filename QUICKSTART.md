# Quick Start Guide

Get up and running with My Activity App in 5 minutes!

## Prerequisites Check

Make sure you have:
- ✅ Node.js installed (`node --version`)
- ✅ MySQL installed and running
- ✅ Flutter SDK installed (`flutter --version`)

## Step 1: Database Setup (2 minutes)

1. Open MySQL:
   ```bash
   mysql -u root -p
   ```

2. Create database and import schema:
   ```sql
   CREATE DATABASE my_activity_db;
   USE my_activity_db;
   source D:/Development/MyActApp/backend/sql/schema.sql;
   ```

   Or use the alternative path:
   ```sql
   source D:/Development/MyActApp/lib/script/database.sql;
   ```

3. Verify tables:
   ```sql
   SHOW TABLES;
   ```
   You should see: `users`, `categories`, `activities`, `activity_images`, `tags`, `activity_tags`, `goals`

## Step 2: Backend Setup (1 minute)

1. Navigate to backend:
   ```bash
   cd D:\Development\MyActApp\backend
   ```

2. Install dependencies (if not done):
   ```bash
   npm install
   ```

3. Copy environment file:
   ```bash
   copy .env.example .env
   ```

4. Edit `.env` and update your MySQL password:
   ```env
   DB_PASSWORD=your_mysql_password
   ```

5. Start the server:
   ```bash
   npm run dev
   ```

   ✅ You should see: `Server is running on http://localhost:3000`

## Step 3: Flutter Setup (2 minutes)

1. Open new terminal and navigate to project root:
   ```bash
   cd D:\Development\MyActApp
   ```

2. Get Flutter dependencies:
   ```bash
   flutter pub get
   ```

3. **IMPORTANT**: Update API endpoint

   Open `lib/config/api_config.dart` and change:
   ```dart
   static const String baseUrl = 'http://YOUR_IP:3000';
   ```

   **For Android Emulator**, use:
   ```dart
   static const String baseUrl = 'http://10.0.2.2:3000';
   ```

   **For Physical Device**, use your computer's IP:
   ```dart
   static const String baseUrl = 'http://192.168.1.XXX:3000';
   ```

   To find your IP:
   - Windows: `ipconfig` (look for IPv4 Address)
   - Mac/Linux: `ifconfig` or `ip addr`

4. Run the app:
   ```bash
   flutter run
   ```

## Step 4: Test the App

1. **Register a new account**
   - Open the app
   - Click "Sign Up"
   - Fill in the form
   - Click "Create Account"

2. **You're in!**
   - You'll be automatically logged in
   - You should see the home page (empty state)

## Troubleshooting

### Backend Issues

**Problem**: `Database connection failed`
- ✅ Check MySQL is running
- ✅ Verify credentials in `.env`
- ✅ Ensure database `my_activity_db` exists

**Problem**: `Port 3000 already in use`
- ✅ Change `PORT` in `.env` to `3001` or another port
- ✅ Update `baseUrl` in Flutter app accordingly

### Flutter Issues

**Problem**: `Connection refused` or `Network error`
- ✅ Check backend is running (`http://localhost:3000` should show welcome message)
- ✅ Verify `baseUrl` in `api_config.dart`
- ✅ For Android emulator, use `10.0.2.2` instead of `localhost`
- ✅ For physical device, ensure phone and computer are on same WiFi

**Problem**: `Packages not found`
- ✅ Run `flutter pub get` again
- ✅ Try `flutter clean` then `flutter pub get`

**Problem**: `Developer Mode not enabled` (Windows)
- ✅ Open Settings → Update & Security → For developers
- ✅ Enable Developer Mode

## Next Steps

Now that everything is running:

1. **Create your first activity**
   - Click the "Add Activity" button
   - Fill in the details
   - Upload a photo
   - Add tags

2. **Explore the features**
   - Create categories
   - Set goals
   - Track your mood
   - Add locations

3. **Customize**
   - Edit your profile
   - Change category colors
   - Create custom tags

## API Testing (Optional)

Test the API with Postman or curl:

```bash
# Register
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","email":"test@example.com","password":"password123"}'

# Login
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"identifier":"test@example.com","password":"password123"}'
```

## Need Help?

- 📖 Check [README.md](README.md) for detailed documentation
- 📚 See [API_DOCUMENTATION.md](API_DOCUMENTATION.md) for API reference
- 🐛 Found a bug? Create an issue!

---

**Happy tracking! 🎉**
