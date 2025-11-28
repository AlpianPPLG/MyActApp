require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');
const db = require('./config/db');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Routes
const authRoutes = require('./routes/user_routes');
const activityRoutes = require('./routes/activity_routes');
const tagRoutes = require('./routes/tag_routes');
const categoryRoutes = require('./routes/category_routes');
const goalRoutes = require('./routes/goal_routes');
const analyticsRoutes = require('./routes/analytics_routes');

app.use('/auth', authRoutes);
app.use('/activity', activityRoutes);
app.use('/tag', tagRoutes);
app.use('/category', categoryRoutes);
app.use('/goal', goalRoutes);
app.use('/analytics', analyticsRoutes);

// Root Route
app.get('/', (req, res) => {
  res.json({ message: 'Welcome to My Activity App API' });
});

// Error Handling Middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    success: false,
    message: 'Something went wrong!',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined
  });
});

// Start Server
app.listen(PORT, () => {
  console.log(`Server is running on http://localhost:${PORT}`);
});
