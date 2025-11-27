CREATE DATABASE IF NOT EXISTS my_activity_db;
USE my_activity_db;

-- 1. Users Table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  full_name VARCHAR(100),
  avatar_url VARCHAR(255),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Categories Table (New: Grouping activities)
CREATE TABLE IF NOT EXISTS categories (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  name VARCHAR(50) NOT NULL,
  icon VARCHAR(50) DEFAULT 'category', -- Material Icon name
  color VARCHAR(20) DEFAULT '0xFF2196F3', -- Hex Color
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. Activities Table (Updated: More metadata)
CREATE TABLE IF NOT EXISTS activities (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  category_id INT, -- Link to Category
  title VARCHAR(255) NOT NULL,
  description TEXT,
  
  -- Location Data
  location_name VARCHAR(255),
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  
  -- Activity Metrics
  duration_minutes INT DEFAULT 0, -- How long the activity took
  mood_score INT CHECK (mood_score BETWEEN 1 AND 5), -- 1 (Bad) to 5 (Great)
  
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);

-- 4. Activity Images (New: Multi-image support)
CREATE TABLE IF NOT EXISTS activity_images (
  id INT AUTO_INCREMENT PRIMARY KEY,
  activity_id INT NOT NULL,
  image_url VARCHAR(255) NOT NULL,
  is_primary BOOLEAN DEFAULT FALSE, -- Cover image
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (activity_id) REFERENCES activities(id) ON DELETE CASCADE
);

-- 5. Tags Table
CREATE TABLE IF NOT EXISTS tags (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  name VARCHAR(50) NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  UNIQUE KEY unique_tag_per_user (user_id, name)
);

-- 6. Activity Tags (Many-to-Many)
CREATE TABLE IF NOT EXISTS activity_tags (
  activity_id INT NOT NULL,
  tag_id INT NOT NULL,
  PRIMARY KEY (activity_id, tag_id),
  FOREIGN KEY (activity_id) REFERENCES activities(id) ON DELETE CASCADE,
  FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);

-- 7. Goals Table (New: Productivity Targets)
CREATE TABLE IF NOT EXISTS goals (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  category_id INT, -- Optional: Goal specific to a category
  title VARCHAR(100) NOT NULL,
  target_count INT DEFAULT 0, -- e.g., 5 times
  target_duration_minutes INT DEFAULT 0, -- e.g., 120 minutes
  period_type ENUM('daily', 'weekly', 'monthly') NOT NULL DEFAULT 'weekly',
  start_date DATE,
  end_date DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);
