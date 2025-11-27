# My Activity App - Full Stack Flutter & Node.js

A professional, feature-rich activity tracking application built with Flutter (frontend) and Node.js + Express + MySQL (backend).

## 🚀 Features

### Backend Features
- ✅ **User Authentication** - JWT-based secure authentication
- ✅ **Activity Management** - CRUD operations for activities
- ✅ **Multi-Image Upload** - Support for multiple images per activity
- ✅ **Category System** - Organize activities with custom categories (icons & colors)
- ✅ **Tag System** - Flexible tagging for activities
- ✅ **Goal Tracking** - Set and track productivity goals (daily/weekly/monthly)
- ✅ **Location Tracking** - Geo-tagging with latitude/longitude
- ✅ **Mood & Duration Tracking** - Track mood scores (1-5) and activity duration
- ✅ **RESTful API** - Clean, well-structured API endpoints

### Frontend Features
- ✅ **Modern UI/UX** - Beautiful Material Design 3 interface
- ✅ **State Management** - Riverpod for scalable state management
- ✅ **Secure Storage** - Flutter Secure Storage for tokens
- ✅ **Image Handling** - Image picker, caching, and multi-upload
- ✅ **Form Validation** - Comprehensive input validation
- ✅ **Responsive Design** - Works on mobile, tablet, and desktop
- ✅ **Dark Mode Ready** - Theme system with light/dark modes
- ✅ **Offline Support** - Cached network images
- ✅ **Pull to Refresh** - Refresh activities with pull gesture

## 📁 Project Structure

```
MyActApp/
├── backend/                    # Node.js Backend
│   ├── config/
│   │   └── db.js              # MySQL connection
│   ├── controllers/
│   │   ├── user_controller.js
│   │   ├── activity_controller.js
│   │   ├── tag_controller.js
│   │   ├── category_controller.js
│   │   └── goal_controller.js
│   ├── middleware/
│   │   ├── auth.js            # JWT authentication
│   │   └── upload.js          # Multer file upload
│   ├── routes/
│   │   ├── user_routes.js
│   │   ├── activity_routes.js
│   │   ├── tag_routes.js
│   │   ├── category_routes.js
│   │   └── goal_routes.js
│   ├── sql/
│   │   └── schema.sql         # Database schema
│   ├── uploads/               # Uploaded images
│   ├── .env                   # Environment variables
│   ├── package.json
│   └── server.js              # Entry point
│
├── lib/                        # Flutter Frontend
│   ├── config/
│   │   ├── api_config.dart    # API endpoints
│   │   └── theme.dart         # App theme
│   ├── constants/
│   │   └── app_constants.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── activity_model.dart
│   │   ├── category_model.dart
│   │   ├── tag_model.dart
│   │   ├── goal_model.dart
│   │   └── activity_image_model.dart
│   ├── services/
│   │   ├── api_client.dart    # Dio HTTP client
│   │   ├── auth_service.dart
│   │   ├── activity_service.dart
│   │   ├── tag_service.dart
│   │   ├── category_service.dart
│   │   └── goal_service.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   └── activity_provider.dart
│   ├── pages/
│   │   ├── auth/
│   │   │   ├── login_page.dart
│   │   │   └── register_page.dart
│   │   └── home/
│   │       └── home_page.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   └── date_utils.dart
│   └── main.dart
│
└── pubspec.yaml
```

## 🛠️ Tech Stack

### Backend
- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: MySQL
- **Authentication**: JWT (jsonwebtoken)
- **Password Hashing**: bcryptjs
- **File Upload**: Multer
- **CORS**: cors
- **Environment**: dotenv

### Frontend
- **Framework**: Flutter (Dart)
- **State Management**: Riverpod
- **HTTP Client**: Dio
- **Secure Storage**: flutter_secure_storage
- **Image Handling**: image_picker, cached_network_image
- **UI Components**: Google Fonts, carousel_slider, shimmer
- **Charts**: fl_chart
- **Location**: geolocator, geocoding

## 📦 Installation

### Prerequisites
- Node.js (v16 or higher)
- MySQL (v8 or higher)
- Flutter SDK (v3.8 or higher)
- Android Studio / Xcode (for mobile development)

### Backend Setup

1. **Navigate to backend directory**
   ```bash
   cd backend
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Configure environment variables**
   Create `.env` file:
   ```env
   PORT=3000
   DB_HOST=localhost
   DB_USER=root
   DB_PASSWORD=your_password
   DB_NAME=my_activity_db
   NODE_ENV=development
   BASE_URL=http://localhost:3000
   JWT_SECRET=your_super_secret_key_change_this
   ```

4. **Create database**
   ```bash
   mysql -u root -p
   ```
   Then run:
   ```sql
   source sql/schema.sql
   ```
   Or manually import `lib/script/database.sql`

5. **Start server**
   ```bash
   npm run dev    # Development with nodemon
   npm start      # Production
   ```

   Server will run on `http://localhost:3000`

### Frontend Setup

1. **Navigate to project root**
   ```bash
   cd MyActApp
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API endpoint**
   Edit `lib/config/api_config.dart`:
   ```dart
   static const String baseUrl = 'http://YOUR_IP:3000'; // Change to your server IP
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 🔌 API Endpoints

### Authentication
- `POST /auth/register` - Register new user
- `POST /auth/login` - Login user
- `GET /auth/profile` - Get user profile (protected)
- `PUT /auth/profile` - Update profile (protected)
- `DELETE /auth/account` - Delete account (protected)

### Activities
- `GET /activity/all` - Get all activities (protected)
- `POST /activity/create` - Create activity (protected)
- `PUT /activity/:id` - Update activity (protected)
- `DELETE /activity/:id` - Delete activity (protected)
- `POST /activity/upload` - Upload image (protected)

### Tags
- `GET /tag/all` - Get all tags (protected)
- `POST /tag/create` - Create tag (protected)
- `DELETE /tag/:id` - Delete tag (protected)

### Categories
- `GET /category/all` - Get all categories (protected)
- `POST /category/create` - Create category (protected)
- `PUT /category/:id` - Update category (protected)
- `DELETE /category/:id` - Delete category (protected)

### Goals
- `GET /goal/all` - Get all goals (protected)
- `POST /goal/create` - Create goal (protected)
- `DELETE /goal/:id` - Delete goal (protected)

## 📊 Database Schema

### Tables
1. **users** - User accounts
2. **categories** - Activity categories
3. **activities** - Main activity records
4. **activity_images** - Multiple images per activity
5. **tags** - User-defined tags
6. **activity_tags** - Many-to-many relationship
7. **goals** - Productivity goals

See `backend/sql/schema.sql` for complete schema.

## 🎨 Features in Detail

### Multi-Image Support
Activities can have multiple images. The first image is automatically set as primary (cover image).

### Location Tracking
Activities can store location name and coordinates for geo-tagging.

### Mood & Duration
Track how you felt (1-5 scale) and how long the activity took.

### Goals System
Set targets like "Exercise 5 times a week" or "Study 10 hours a month".

### Category Customization
Create categories with custom icons and colors for better organization.

## 🔐 Security

- Passwords are hashed using bcryptjs
- JWT tokens for authentication
- Secure storage for tokens on mobile
- Input validation on both client and server
- SQL injection protection with parameterized queries
- File upload validation (size, type)

## 🚧 Roadmap

- [ ] Analytics Dashboard
- [ ] Export data (PDF, CSV)
- [ ] Social features (share activities)
- [ ] Notifications & Reminders
- [ ] Dark mode toggle
- [ ] Multi-language support
- [ ] Cloud backup
- [ ] Web version

## 📝 License

MIT License - feel free to use this project for learning or commercial purposes.

## 👨‍💻 Author

Built with ❤️ by Your Name

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

---

**Happy Coding! 🚀**
