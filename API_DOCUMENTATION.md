# API Documentation

## Base URL
```
http://localhost:3000
```

## Authentication

All protected endpoints require a Bearer token in the Authorization header:
```
Authorization: Bearer <your_jwt_token>
```

---

## 1. User Authentication

### Register
**POST** `/auth/register`

**Request Body:**
```json
{
  "username": "johndoe",
  "email": "john@example.com",
  "password": "password123",
  "full_name": "John Doe"
}
```

**Response:**
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "id": 1,
    "username": "johndoe",
    "email": "john@example.com",
    "full_name": "John Doe"
  }
}
```

### Login
**POST** `/auth/login`

**Request Body:**
```json
{
  "identifier": "john@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 1,
      "username": "johndoe",
      "email": "john@example.com",
      "full_name": "John Doe",
      "avatar_url": null
    }
  }
}
```

### Get Profile
**GET** `/auth/profile` 🔒

**Response:**
```json
{
  "success": true,
  "data": {
    "id": 1,
    "username": "johndoe",
    "email": "john@example.com",
    "full_name": "John Doe",
    "avatar_url": null,
    "created_at": "2025-11-27T00:00:00.000Z"
  }
}
```

### Update Profile
**PUT** `/auth/profile` 🔒

**Request Body:**
```json
{
  "full_name": "John Smith",
  "email": "johnsmith@example.com",
  "password": "newpassword123"
}
```

### Delete Account
**DELETE** `/auth/account` 🔒

---

## 2. Activities

### Get All Activities
**GET** `/activity/all` 🔒

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "Morning Run",
      "description": "5km run in the park",
      "category": {
        "id": 1,
        "name": "Health",
        "color": "0xFF10B981",
        "icon": "favorite"
      },
      "location": {
        "name": "Central Park",
        "lat": 40.785091,
        "lng": -73.968285
      },
      "metrics": {
        "duration": 30,
        "mood": 5
      },
      "created_at": "2025-11-27T06:00:00.000Z",
      "updated_at": "2025-11-27T06:00:00.000Z",
      "tags": [
        {"id": 1, "name": "exercise"},
        {"id": 2, "name": "outdoor"}
      ],
      "images": [
        {
          "id": 1,
          "url": "http://localhost:3000/uploads/image1.jpg",
          "is_primary": true
        }
      ]
    }
  ]
}
```

### Create Activity
**POST** `/activity/create` 🔒

**Request Body:**
```json
{
  "title": "Morning Run",
  "description": "5km run in the park",
  "category_id": 1,
  "location_name": "Central Park",
  "latitude": 40.785091,
  "longitude": -73.968285,
  "duration_minutes": 30,
  "mood_score": 5,
  "tags": [1, 2],
  "images": [
    "http://localhost:3000/uploads/image1.jpg",
    "http://localhost:3000/uploads/image2.jpg"
  ]
}
```

### Update Activity
**PUT** `/activity/:id` 🔒

**Request Body:** Same as Create Activity

### Delete Activity
**DELETE** `/activity/:id` 🔒

### Upload Image
**POST** `/activity/upload` 🔒

**Request:** multipart/form-data
- Field name: `image`
- File: Image file (jpg, png, webp)

**Response:**
```json
{
  "success": true,
  "message": "Image uploaded successfully",
  "data": {
    "imageUrl": "http://localhost:3000/uploads/1234567890-image.jpg"
  }
}
```

---

## 3. Categories

### Get All Categories
**GET** `/category/all` 🔒

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "user_id": 1,
      "name": "Health",
      "icon": "favorite",
      "color": "0xFF10B981",
      "created_at": "2025-11-27T00:00:00.000Z"
    }
  ]
}
```

### Create Category
**POST** `/category/create` 🔒

**Request Body:**
```json
{
  "name": "Health",
  "icon": "favorite",
  "color": "0xFF10B981"
}
```

### Update Category
**PUT** `/category/:id` 🔒

### Delete Category
**DELETE** `/category/:id` 🔒

---

## 4. Tags

### Get All Tags
**GET** `/tag/all` 🔒

### Create Tag
**POST** `/tag/create` 🔒

**Request Body:**
```json
{
  "name": "exercise"
}
```

### Delete Tag
**DELETE** `/tag/:id` 🔒

---

## 5. Goals

### Get All Goals
**GET** `/goal/all` 🔒

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "user_id": 1,
      "category_id": 1,
      "title": "Exercise 5 times a week",
      "target_count": 5,
      "target_duration_minutes": 0,
      "period_type": "weekly",
      "start_date": "2025-11-27",
      "end_date": null,
      "is_active": true,
      "created_at": "2025-11-27T00:00:00.000Z",
      "category": {
        "id": 1,
        "name": "Health",
        "color": "0xFF10B981"
      }
    }
  ]
}
```

### Create Goal
**POST** `/goal/create` 🔒

**Request Body:**
```json
{
  "title": "Exercise 5 times a week",
  "category_id": 1,
  "target_count": 5,
  "target_duration_minutes": 0,
  "period_type": "weekly",
  "start_date": "2025-11-27",
  "end_date": null
}
```

### Delete Goal
**DELETE** `/goal/:id` 🔒

---

## Error Responses

All endpoints may return error responses in this format:

```json
{
  "success": false,
  "message": "Error message here"
}
```

**Common HTTP Status Codes:**
- `200` - Success
- `201` - Created
- `400` - Bad Request
- `401` - Unauthorized
- `403` - Forbidden
- `404` - Not Found
- `409` - Conflict (e.g., duplicate username)
- `500` - Internal Server Error
