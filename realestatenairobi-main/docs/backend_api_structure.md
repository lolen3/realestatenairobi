
# NairobiHomes Premium Real Estate Platform - Backend API
# Complete REST API implementation with Node.js, Express, and MySQL

## Package.json
{
  "name": "nairobiHomes-backend",
  "version": "1.0.0",
  "description": "Premium real estate platform backend API for Nairobi properties",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js",
    "test": "jest"
  },
  "dependencies": {
    "express": "^4.18.2",
    "mysql2": "^3.6.0",
    "bcryptjs": "^2.4.3",
    "jsonwebtoken": "^9.0.2",
    "cors": "^2.8.5",
    "dotenv": "^16.3.1",
    "multer": "^1.4.5-lts.1",
    "helmet": "^7.0.0",
    "express-rate-limit": "^6.8.1",
    "express-validator": "^7.0.1",
    "nodemailer": "^6.9.4",
    "sharp": "^0.32.5",
    "swagger-ui-express": "^5.0.0",
    "swagger-jsdoc": "^6.2.8",
    "morgan": "^1.10.0",
    "compression": "^1.7.4"
  },
  "devDependencies": {
    "nodemon": "^3.0.1",
    "jest": "^29.6.2"
  }
}

## Server.js - Main Application File
const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const compression = require('compression');
const morgan = require('morgan');
require('dotenv').config();

const app = express();

// Security middleware
app.use(helmet());
app.use(compression());
app.use(morgan('combined'));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: 'Too many requests from this IP, please try again later.'
});
app.use('/api/', limiter);

// CORS configuration
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true
}));

// Body parsing middleware
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Database configuration
const db = mysql.createConnection({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'nairobihomes',
  multipleStatements: true
});

// Connect to database
db.connect((err) => {
  if (err) {
    console.error('Database connection error:', err);
    process.exit(1);
  }
  console.log('Connected to MySQL database');
});

// Routes
app.use('/api/auth', require('./routes/auth'));
app.use('/api/properties', require('./routes/properties'));
app.use('/api/areas', require('./routes/areas'));
app.use('/api/users', require('./routes/users'));
app.use('/api/inquiries', require('./routes/inquiries'));
app.use('/api/favorites', require('./routes/favorites'));
app.use('/api/reviews', require('./routes/reviews'));
app.use('/api/analytics', require('./routes/analytics'));
app.use('/api/admin', require('./routes/admin'));

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({
    success: false,
    message: 'Something went wrong!',
    error: process.env.NODE_ENV === 'production' ? {} : err.message
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});

module.exports = app;

## Routes/auth.js - Authentication Routes
const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { body, validationResult } = require('express-validator');
const router = express.Router();

// Register user
router.post('/register', [
  body('email').isEmail().normalizeEmail(),
  body('password').isLength({ min: 6 }),
  body('firstName').trim().isLength({ min: 2 }),
  body('lastName').trim().isLength({ min: 2 }),
  body('phone').isMobilePhone()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        success: false,
        errors: errors.array()
      });
    }

    const { firstName, lastName, email, phone, password, userType } = req.body;

    // Check if user exists
    const checkUser = 'SELECT * FROM users WHERE email = ? OR phone_number = ?';
    db.query(checkUser, [email, phone], async (err, results) => {
      if (err) {
        return res.status(500).json({
          success: false,
          message: 'Database error'
        });
      }

      if (results.length > 0) {
        return res.status(400).json({
          success: false,
          message: 'User already exists'
        });
      }

      // Hash password
      const hashedPassword = await bcrypt.hash(password, 10);

      // Create user
      const createUser = `
        INSERT INTO users (first_name, last_name, email, phone_number, password_hash, user_type)
        VALUES (?, ?, ?, ?, ?, ?)
      `;

      db.query(createUser, [firstName, lastName, email, phone, hashedPassword, userType || 'buyer'], (err, result) => {
        if (err) {
          return res.status(500).json({
            success: false,
            message: 'Failed to create user'
          });
        }

        // Generate JWT token
        const token = jwt.sign(
          { userId: result.insertId, email, userType: userType || 'buyer' },
          process.env.JWT_SECRET,
          { expiresIn: '24h' }
        );

        res.status(201).json({
          success: true,
          message: 'User created successfully',
          token,
          user: {
            id: result.insertId,
            firstName,
            lastName,
            email,
            phone,
            userType: userType || 'buyer'
          }
        });
      });
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// Login user
router.post('/login', [
  body('email').isEmail().normalizeEmail(),
  body('password').notEmpty()
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({
        success: false,
        errors: errors.array()
      });
    }

    const { email, password } = req.body;

    // Find user
    const findUser = 'SELECT * FROM users WHERE email = ? AND is_active = 1';
    db.query(findUser, [email], async (err, results) => {
      if (err) {
        return res.status(500).json({
          success: false,
          message: 'Database error'
        });
      }

      if (results.length === 0) {
        return res.status(401).json({
          success: false,
          message: 'Invalid credentials'
        });
      }

      const user = results[0];

      // Verify password
      const isValidPassword = await bcrypt.compare(password, user.password_hash);
      if (!isValidPassword) {
        return res.status(401).json({
          success: false,
          message: 'Invalid credentials'
        });
      }

      // Update last login
      const updateLogin = 'UPDATE users SET last_login = NOW() WHERE user_id = ?';
      db.query(updateLogin, [user.user_id]);

      // Generate JWT token
      const token = jwt.sign(
        { userId: user.user_id, email: user.email, userType: user.user_type },
        process.env.JWT_SECRET,
        { expiresIn: '24h' }
      );

      res.json({
        success: true,
        message: 'Login successful',
        token,
        user: {
          id: user.user_id,
          firstName: user.first_name,
          lastName: user.last_name,
          email: user.email,
          phone: user.phone_number,
          userType: user.user_type
        }
      });
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

module.exports = router;

## Routes/properties.js - Property Management Routes
const express = require('express');
const { body, validationResult } = require('express-validator');
const authMiddleware = require('../middleware/auth');
const router = express.Router();

// Get all properties with filtering and pagination
router.get('/', (req, res) => {
  const {
    page = 1,
    limit = 12,
    area,
    priceMin,
    priceMax,
    bedrooms,
    propertyType,
    sort = 'newest',
    featured
  } = req.query;

  const offset = (page - 1) * limit;

  let query = `
    SELECT p.*, a.name as area_name, pt.type_name as property_type_name,
           pi.image_url as primary_image,
           CONCAT(u.first_name, ' ', u.last_name) as owner_name
    FROM properties p
    LEFT JOIN areas a ON p.area_id = a.area_id
    LEFT JOIN property_types pt ON p.property_type_id = pt.type_id
    LEFT JOIN property_images pi ON p.property_id = pi.property_id AND pi.is_primary = 1
    LEFT JOIN users u ON p.owner_id = u.user_id
    WHERE p.status = 'active'
  `;

  const params = [];

  // Add filters
  if (area) {
    query += ' AND a.name = ?';
    params.push(area);
  }

  if (priceMin) {
    query += ' AND p.price >= ?';
    params.push(priceMin);
  }

  if (priceMax) {
    query += ' AND p.price <= ?';
    params.push(priceMax);
  }

  if (bedrooms) {
    query += ' AND p.bedrooms >= ?';
    params.push(bedrooms);
  }

  if (propertyType) {
    query += ' AND pt.type_name = ?';
    params.push(propertyType);
  }

  if (featured === 'true') {
    query += ' AND p.featured = 1';
  }

  // Add sorting
  switch (sort) {
    case 'price-asc':
      query += ' ORDER BY p.price ASC';
      break;
    case 'price-desc':
      query += ' ORDER BY p.price DESC';
      break;
    case 'area-asc':
      query += ' ORDER BY p.square_meters ASC';
      break;
    case 'area-desc':
      query += ' ORDER BY p.square_meters DESC';
      break;
    default:
      query += ' ORDER BY p.created_at DESC';
  }

  // Add pagination
  query += ' LIMIT ? OFFSET ?';
  params.push(parseInt(limit), parseInt(offset));

  db.query(query, params, (err, results) => {
    if (err) {
      return res.status(500).json({
        success: false,
        message: 'Database error',
        error: err.message
      });
    }

    // Get total count for pagination
    let countQuery = 'SELECT COUNT(*) as total FROM properties p LEFT JOIN areas a ON p.area_id = a.area_id WHERE p.status = "active"';
    const countParams = [];

    if (area) {
      countQuery += ' AND a.name = ?';
      countParams.push(area);
    }

    db.query(countQuery, countParams, (err, countResult) => {
      if (err) {
        return res.status(500).json({
          success: false,
          message: 'Database error'
        });
      }

      const total = countResult[0].total;
      const totalPages = Math.ceil(total / limit);

      res.json({
        success: true,
        data: results,
        pagination: {
          page: parseInt(page),
          limit: parseInt(limit),
          total,
          totalPages,
          hasNext: page < totalPages,
          hasPrev: page > 1
        }
      });
    });
  });
});

// Get single property by ID
router.get('/:id', (req, res) => {
  const propertyId = req.params.id;

  const query = `
    SELECT p.*, a.name as area_name, pt.type_name as property_type_name,
           CONCAT(u.first_name, ' ', u.last_name) as owner_name,
           u.email as owner_email, u.phone_number as owner_phone
    FROM properties p
    LEFT JOIN areas a ON p.area_id = a.area_id
    LEFT JOIN property_types pt ON p.property_type_id = pt.type_id
    LEFT JOIN users u ON p.owner_id = u.user_id
    WHERE p.property_id = ? AND p.status = 'active'
  `;

  db.query(query, [propertyId], (err, results) => {
    if (err) {
      return res.status(500).json({
        success: false,
        message: 'Database error'
      });
    }

    if (results.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Property not found'
      });
    }

    const property = results[0];

    // Get property images
    const imagesQuery = 'SELECT * FROM property_images WHERE property_id = ? ORDER BY sort_order';
    db.query(imagesQuery, [propertyId], (err, images) => {
      if (err) {
        return res.status(500).json({
          success: false,
          message: 'Database error'
        });
      }

      // Update view count
      const updateViewQuery = 'UPDATE properties SET views_count = views_count + 1 WHERE property_id = ?';
      db.query(updateViewQuery, [propertyId]);

      res.json({
        success: true,
        data: {
          ...property,
          images: images
        }
      });
    });
  });
});

// Create new property (authenticated users only)
router.post('/', authMiddleware, [
  body('title').trim().isLength({ min: 5 }),
  body('description').trim().isLength({ min: 20 }),
  body('price').isNumeric(),
  body('bedrooms').isInt({ min: 1 }),
  body('bathrooms').isInt({ min: 1 }),
  body('squareMeters').isInt({ min: 1 }),
  body('areaId').isInt({ min: 1 })
], (req, res) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({
      success: false,
      errors: errors.array()
    });
  }

  const {
    title, description, propertyTypeId, areaId, address, price, priceType,
    bedrooms, bathrooms, squareMeters, plotSize, yearBuilt, propertyCondition,
    furnishingStatus, parkingSpaces, floors, floorNumber, balcony, garden,
    swimmingPool, securityFeatures, amenities, nearbyPlaces
  } = req.body;

  const query = `
    INSERT INTO properties (
      title, description, property_type_id, area_id, address, price, price_type,
      bedrooms, bathrooms, square_meters, plot_size, year_built, property_condition,
      furnishing_status, parking_spaces, floors, floor_number, balcony, garden,
      swimming_pool, security_features, amenities, nearby_places, owner_id
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `;

  const params = [
    title, description, propertyTypeId, areaId, address, price, priceType,
    bedrooms, bathrooms, squareMeters, plotSize, yearBuilt, propertyCondition,
    furnishingStatus, parkingSpaces, floors, floorNumber, balcony, garden,
    swimmingPool, JSON.stringify(securityFeatures), JSON.stringify(amenities),
    JSON.stringify(nearbyPlaces), req.user.userId
  ];

  db.query(query, params, (err, result) => {
    if (err) {
      return res.status(500).json({
        success: false,
        message: 'Failed to create property',
        error: err.message
      });
    }

    res.status(201).json({
      success: true,
      message: 'Property created successfully',
      propertyId: result.insertId
    });
  });
});

module.exports = router;

## Routes/areas.js - Area Management Routes
const express = require('express');
const router = express.Router();

// Get all areas
router.get('/', (req, res) => {
  const query = `
    SELECT a.*, 
           COUNT(p.property_id) as total_properties,
           COUNT(CASE WHEN p.status = 'active' THEN 1 END) as available_properties
    FROM areas a
    LEFT JOIN properties p ON a.area_id = p.area_id
    GROUP BY a.area_id
    ORDER BY a.featured DESC, a.name ASC
  `;

  db.query(query, (err, results) => {
    if (err) {
      return res.status(500).json({
        success: false,
        message: 'Database error'
      });
    }

    res.json({
      success: true,
      data: results
    });
  });
});

// Get single area by ID or name
router.get('/:identifier', (req, res) => {
  const identifier = req.params.identifier;
  const isNumeric = /^\d+$/.test(identifier);

  const query = `
    SELECT a.*, 
           COUNT(p.property_id) as total_properties,
           COUNT(CASE WHEN p.status = 'active' THEN 1 END) as available_properties,
           AVG(p.price) as average_price
    FROM areas a
    LEFT JOIN properties p ON a.area_id = p.area_id
    WHERE ${isNumeric ? 'a.area_id = ?' : 'a.name = ?'}
    GROUP BY a.area_id
  `;

  db.query(query, [identifier], (err, results) => {
    if (err) {
      return res.status(500).json({
        success: false,
        message: 'Database error'
      });
    }

    if (results.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Area not found'
      });
    }

    res.json({
      success: true,
      data: results[0]
    });
  });
});

module.exports = router;

## Middleware/auth.js - Authentication Middleware
const jwt = require('jsonwebtoken');

const authMiddleware = (req, res, next) => {
  const token = req.header('Authorization')?.replace('Bearer ', '');

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'No token, authorization denied'
    });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    res.status(401).json({
      success: false,
      message: 'Token is not valid'
    });
  }
};

module.exports = authMiddleware;

## .env file configuration
NODE_ENV=development
PORT=5000
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=nairobihomes
JWT_SECRET=your_jwt_secret_key
FRONTEND_URL=http://localhost:3000
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USER=your_email@gmail.com
EMAIL_PASS=your_app_password
