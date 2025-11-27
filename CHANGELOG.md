# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2025-11-27

### 🎉 Initial Release

#### Backend Features
- ✅ User authentication system (register, login, JWT)
- ✅ Activity CRUD operations
- ✅ Multi-image upload support
- ✅ Category management with custom icons & colors
- ✅ Tag system with many-to-many relationships
- ✅ Goal tracking (daily/weekly/monthly)
- ✅ Location tracking (geo-tagging)
- ✅ Mood & duration tracking
- ✅ RESTful API architecture
- ✅ MySQL database with normalized schema
- ✅ Secure password hashing (bcryptjs)
- ✅ File upload with Multer
- ✅ CORS configuration
- ✅ Environment-based configuration

#### Frontend Features
- ✅ Modern Material Design 3 UI
- ✅ Authentication flow (login/register)
- ✅ Home page with activity list
- ✅ State management with Riverpod
- ✅ Secure token storage
- ✅ Form validation
- ✅ Image picker integration
- ✅ Cached network images
- ✅ Pull-to-refresh
- ✅ Loading states
- ✅ Empty states
- ✅ Error handling
- ✅ Google Fonts (Inter)
- ✅ Light theme (dark mode ready)

#### Database Schema
- ✅ users table
- ✅ categories table
- ✅ activities table
- ✅ activity_images table
- ✅ tags table
- ✅ activity_tags table (junction)
- ✅ goals table

#### Documentation
- ✅ README.md with comprehensive guide
- ✅ API_DOCUMENTATION.md with all endpoints
- ✅ QUICKSTART.md for easy setup
- ✅ PROJECT_SUMMARY.md with architecture
- ✅ CHANGELOG.md (this file)

### 📦 Dependencies

#### Backend
- express: ^5.1.0
- mysql2: ^3.15.3
- bcryptjs: ^2.4.3
- jsonwebtoken: ^9.0.2
- multer: ^2.0.2
- cors: ^2.8.5
- dotenv: ^17.2.3
- nodemon: ^3.1.11 (dev)

#### Frontend
- flutter_riverpod: ^2.5.1
- dio: ^5.4.0
- flutter_secure_storage: ^9.0.0
- image_picker: ^1.0.7
- cached_network_image: ^3.3.1
- google_fonts: ^6.1.0
- geolocator: ^11.0.0
- geocoding: ^3.0.0
- fl_chart: ^0.66.2
- intl: ^0.19.0
- carousel_slider: ^4.2.1
- shimmer: ^3.0.0
- flutter_slidable: ^3.0.1
- flutter_spinkit: ^5.2.0

### 🔧 Configuration Files
- ✅ .env.example for backend
- ✅ .gitignore for backend
- ✅ pubspec.yaml for Flutter
- ✅ Database schema SQL files

### 📝 Known Issues
- None at initial release

### 🔮 Planned for v1.1.0
- [ ] Add Activity page (full implementation)
- [ ] Activity Detail page
- [ ] Edit Activity functionality
- [ ] Categories management page
- [ ] Tags management page
- [ ] Goals management page
- [ ] Profile page
- [ ] Settings page
- [ ] Analytics dashboard
- [ ] Search & filter functionality
- [ ] Dark mode toggle

---

## Version Format

This project follows [Semantic Versioning](https://semver.org/):
- **MAJOR** version for incompatible API changes
- **MINOR** version for new functionality (backwards compatible)
- **PATCH** version for bug fixes (backwards compatible)

## Categories

- **Added** for new features
- **Changed** for changes in existing functionality
- **Deprecated** for soon-to-be removed features
- **Removed** for removed features
- **Fixed** for bug fixes
- **Security** for vulnerability fixes
