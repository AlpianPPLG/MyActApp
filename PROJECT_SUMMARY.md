# My Activity App - Project Summary

## 📋 Overview

**My Activity App** adalah aplikasi full-stack modern untuk tracking aktivitas harian dengan fitur-fitur enterprise-level. Dibangun menggunakan Flutter untuk frontend dan Node.js + Express + MySQL untuk backend.

## 🎯 Tujuan Aplikasi

Membantu pengguna untuk:
- 📝 Mencatat aktivitas harian dengan detail lengkap
- 📸 Menyimpan foto/bukti kegiatan (multi-image support)
- 🏷️ Mengorganisir aktivitas dengan kategori dan tag
- 📍 Geo-tagging lokasi aktivitas
- 😊 Tracking mood dan durasi aktivitas
- 🎯 Menetapkan dan melacak goal/target produktivitas
- 📊 Melihat statistik dan analitik aktivitas

## 🏗️ Arsitektur Sistem

### Backend Architecture
```
┌─────────────────────────────────────────────┐
│           Client (Flutter App)              │
└─────────────────┬───────────────────────────┘
                  │ HTTP/REST API
                  │ JWT Authentication
┌─────────────────▼───────────────────────────┐
│         Express.js Server (Node.js)         │
│  ┌─────────────────────────────────────┐   │
│  │  Middleware Layer                   │   │  
│  │  - CORS                             │   │
│  │  - JWT Auth                         │   │
│  │  - Multer (File Upload)             │   │
│  └─────────────────────────────────────┘   │
│  ┌─────────────────────────────────────┐   │
│  │  Routes Layer                       │   │
│  │  - /auth                            │   │
│  │  - /activity                         │   │
│  │  - /category                         │   │
│  │  - /tag                              │   │
│  │  - /goal                             │   │
│  └─────────────────────────────────────┘   │
│  ┌─────────────────────────────────────┐   │
│  │  Controllers Layer                  │   │
│  │  - Business Logic                   │   │
│  │  - Validation                       │   │
│  │  - Error Handling                   │   │
│  └─────────────────────────────────────┘   │
└─────────────────┬───────────────────────────┘
                  │ MySQL2 Driver
┌─────────────────▼───────────────────────────┐
│           MySQL Database                    │
│  - users                                    │
│  - categories                               │
│  - activities                               │
│  - activity_images                          │
│  - tags                                     │
│  - activity_tags                            │
│  - goals                                    │
└─────────────────────────────────────────────┘
```

### Frontend Architecture (Flutter)
```
┌─────────────────────────────────────────────┐
│              UI Layer (Pages)               │
│  - Login/Register                           │
│  - Home/Dashboard                           │
│  - Add/Edit Activity                        │
│  - Categories/Tags Management               │
│  - Profile/Settings                         │
└─────────────────┬───────────────────────────┘
                  │
┌─────────────────▼───────────────────────────┐
│      State Management (Riverpod)            │
│  - AuthProvider                             │
│  - ActivityProvider                         │
│  - CategoryProvider                         │
│  - TagProvider                              │
└─────────────────┬───────────────────────────┘
                  │
┌─────────────────▼───────────────────────────┐
│          Service Layer (API)                │
│  - ApiClient (Dio)                          │
│  - AuthService                              │
│  - ActivityService                          │
│  - CategoryService                          │
│  - TagService                               │
└─────────────────┬───────────────────────────┘
                  │
┌─────────────────▼───────────────────────────┐
│            Models Layer                     │
│  - UserModel                                │
│  - ActivityModel                            │
│  - CategoryModel                            │
│  - TagModel                                 │
│  - GoalModel                                │
└─────────────────────────────────────────────┘
```

## 🗄️ Database Schema

### Entity Relationship Diagram (ERD)

```
┌──────────────┐
│    users     │
│──────────────│
│ id (PK)      │◄────┐
│ username     │     │
│ email        │     │
│ password     │     │
│ full_name    │     │
│ avatar_url   │     │
└──────────────┘     │
                     │
        ┌────────────┼────────────┬────────────┐
        │            │            │            │
┌───────▼──────┐ ┌──▼─────────┐ ┌▼──────────┐ │
│ categories   │ │    tags    │ │   goals   │ │
│──────────────│ │────────────│ │───────────│ │
│ id (PK)      │ │ id (PK)    │ │ id (PK)   │ │
│ user_id (FK) │ │ user_id(FK)│ │ user_id   │ │
│ name         │ │ name       │ │ title     │ │
│ icon         │ └────────────┘ │ target... │ │
│ color        │        │       └───────────┘ │
└──────┬───────┘        │                     │
       │                │                     │
       │         ┌──────▼──────────┐          │
       │         │ activity_tags   │          │
       │         │─────────────────│          │
       │         │ activity_id (FK)│          │
       │         │ tag_id (FK)     │          │
       │         └─────────────────┘          │
       │                │                     │
┌──────▼────────────────▼──────┐              │
│        activities            │◄─────────────┘
│──────────────────────────────│
│ id (PK)                      │
│ user_id (FK)                 │
│ category_id (FK)             │
│ title                        │
│ description                  │
│ location_name                │
│ latitude, longitude          │
│ duration_minutes             │
│ mood_score                   │
└──────┬───────────────────────┘
       │
┌──────▼──────────────┐
│  activity_images    │
│─────────────────────│
│ id (PK)             │
│ activity_id (FK)    │
│ image_url           │
│ is_primary          │
└─────────────────────┘
```

## 🔑 Fitur Utama

### 1. Authentication & User Management
- ✅ Register dengan validasi (username, email, password)
- ✅ Login dengan JWT token
- ✅ Password hashing dengan bcryptjs
- ✅ Secure token storage di Flutter Secure Storage
- ✅ Update profile (nama, email, password)
- ✅ Delete account (cascade delete semua data user)

### 2. Activity Management
- ✅ CRUD operations (Create, Read, Update, Delete)
- ✅ Multi-image upload (hingga 10 gambar per aktivitas)
- ✅ Primary image selection (cover image)
- ✅ Rich text description
- ✅ Geo-tagging (nama lokasi + koordinat)
- ✅ Duration tracking (dalam menit)
- ✅ Mood scoring (1-5 scale)
- ✅ Timestamp (created_at, updated_at)

### 3. Category System
- ✅ Custom categories dengan nama, ikon, dan warna
- ✅ Material Icons support
- ✅ Hex color picker
- ✅ Link activities ke categories
- ✅ Category-based filtering

### 4. Tag System
- ✅ Flexible tagging
- ✅ Many-to-many relationship
- ✅ Tag-based search/filter
- ✅ Auto-complete suggestions

### 5. Goal Tracking
- ✅ Set productivity targets
- ✅ Period types: Daily, Weekly, Monthly
- ✅ Target by count atau duration
- ✅ Link to specific categories
- ✅ Active/inactive status
- ✅ Date range (start_date, end_date)

### 6. UI/UX Features
- ✅ Modern Material Design 3
- ✅ Custom theme dengan Google Fonts (Inter)
- ✅ Light & Dark mode support
- ✅ Responsive layout (mobile, tablet, desktop)
- ✅ Pull-to-refresh
- ✅ Loading states & shimmer effects
- ✅ Empty states dengan illustrations
- ✅ Form validation dengan error messages
- ✅ Snackbar notifications
- ✅ Smooth animations & transitions

## 📦 Dependencies

### Backend (Node.js)
```json
{
  "express": "^5.1.0",
  "mysql2": "^3.15.3",
  "bcryptjs": "^2.4.3",
  "jsonwebtoken": "^9.0.2",
  "multer": "^2.0.2",
  "cors": "^2.8.5",
  "dotenv": "^17.2.3"
}
```

### Frontend (Flutter)
```yaml
dependencies:
  flutter_riverpod: ^2.5.1      # State management
  dio: ^5.4.0                   # HTTP client
  flutter_secure_storage: ^9.0.0 # Secure token storage
  image_picker: ^1.0.7          # Image selection
  cached_network_image: ^3.3.1  # Image caching
  google_fonts: ^6.1.0          # Typography
  geolocator: ^11.0.0           # Location services
  fl_chart: ^0.66.2             # Charts & analytics
  intl: ^0.19.0                 # Internationalization
```

## 🔒 Security Features

1. **Password Security**
   - Bcrypt hashing (salt rounds: 10)
   - Minimum 6 characters
   - Never stored in plaintext

2. **Authentication**
   - JWT tokens dengan 7 hari expiry
   - Bearer token di Authorization header
   - Auto-logout on 401 Unauthorized

3. **Input Validation**
   - Server-side validation semua inputs
   - Client-side validation untuk UX
   - SQL injection protection (parameterized queries)
   - XSS protection

4. **File Upload Security**
   - File type validation (image only)
   - File size limit (5MB)
   - Unique filename generation
   - Stored outside web root

5. **API Security**
   - CORS configuration
   - Rate limiting (future)
   - Request sanitization

## 📊 API Endpoints Summary

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | /auth/register | ❌ | Register new user |
| POST | /auth/login | ❌ | Login user |
| GET | /auth/profile | ✅ | Get user profile |
| PUT | /auth/profile | ✅ | Update profile |
| DELETE | /auth/account | ✅ | Delete account |
| GET | /activity/all | ✅ | Get all activities |
| POST | /activity/create | ✅ | Create activity |
| PUT | /activity/:id | ✅ | Update activity |
| DELETE | /activity/:id | ✅ | Delete activity |
| POST | /activity/upload | ✅ | Upload image |
| GET | /tag/all | ✅ | Get all tags |
| POST | /tag/create | ✅ | Create tag |
| DELETE | /tag/:id | ✅ | Delete tag |
| GET | /category/all | ✅ | Get all categories |
| POST | /category/create | ✅ | Create category |
| PUT | /category/:id | ✅ | Update category |
| DELETE | /category/:id | ✅ | Delete category |
| GET | /goal/all | ✅ | Get all goals |
| POST | /goal/create | ✅ | Create goal |
| DELETE | /goal/:id | ✅ | Delete goal |

## 🚀 Performance Optimizations

### Backend
- Connection pooling untuk MySQL
- Async/await untuk non-blocking I/O
- Efficient JOIN queries
- Indexed database columns (PK, FK)

### Frontend
- Image caching dengan cached_network_image
- Lazy loading untuk lists
- State management dengan Riverpod (minimal rebuilds)
- Debouncing untuk search inputs
- Pagination support (ready for implementation)

## 📱 Platform Support

- ✅ Android (API 21+)
- ✅ iOS (iOS 12+)
- ✅ Web (Chrome, Firefox, Safari)
- ✅ Windows Desktop
- ✅ macOS Desktop
- ✅ Linux Desktop

## 🔮 Future Enhancements

### Phase 2 (Planned)
- [ ] Analytics dashboard dengan charts
- [ ] Export data (PDF, CSV, Excel)
- [ ] Calendar view untuk activities
- [ ] Search & advanced filtering
- [ ] Notifications & reminders
- [ ] Offline mode dengan local database

### Phase 3 (Planned)
- [ ] Social features (share activities)
- [ ] Multi-user collaboration
- [ ] Cloud backup & sync
- [ ] AI-powered insights
- [ ] Voice input
- [ ] Widgets untuk home screen

## 📈 Scalability Considerations

1. **Database**
   - Indexed columns untuk fast queries
   - Normalized schema (3NF)
   - Ready for sharding/replication

2. **Backend**
   - Stateless API (horizontal scaling ready)
   - Environment-based configuration
   - Docker-ready architecture

3. **Frontend**
   - Modular architecture
   - Reusable components
   - Clean separation of concerns

## 🎓 Learning Outcomes

Project ini mencakup:
- ✅ Full-stack development (Flutter + Node.js)
- ✅ RESTful API design
- ✅ Database design & normalization
- ✅ Authentication & authorization
- ✅ State management (Riverpod)
- ✅ File upload handling
- ✅ Image processing
- ✅ Geolocation services
- ✅ Form validation
- ✅ Error handling
- ✅ Security best practices

## 📄 Documentation Files

1. **README.md** - Main documentation
2. **API_DOCUMENTATION.md** - Complete API reference
3. **QUICKSTART.md** - 5-minute setup guide
4. **PROJECT_SUMMARY.md** - This file (overview)

## 👨‍💻 Development Team

- **Backend Developer**: Node.js + Express + MySQL
- **Frontend Developer**: Flutter + Dart
- **Database Designer**: MySQL Schema
- **UI/UX Designer**: Material Design 3

## 📞 Support & Contact

For questions or issues:
- 📧 Email: support@myactivityapp.com
- 🐛 Issues: GitHub Issues
- 💬 Discussions: GitHub Discussions

---

**Built with ❤️ using Flutter & Node.js**

*Last Updated: November 27, 2025*
