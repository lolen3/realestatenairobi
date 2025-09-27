
# NairobiHomes Premium Real Estate Platform - Complete Setup Guide

## Project Overview
A comprehensive, premium real estate platform specifically designed for the Nairobi market, featuring modern UI, robust backend API, comprehensive database structure, and advanced functionality.

## Tech Stack
- **Frontend**: HTML5, TailwindCSS, JavaScript (ES6+), Alpine.js
- **Backend**: Node.js, Express.js, MySQL, JWT Authentication
- **Database**: MySQL with comprehensive schema
- **Security**: Helmet.js, Rate limiting, Input validation
- **File Upload**: Multer with image processing
- **Email**: Nodemailer integration

## Project Structure
```
nairobihomes-platform/
├── frontend/
│   ├── index.html (Main homepage)
│   ├── properties.html (Property listings)
│   ├── areas.html (Area guides)
│   ├── about.html (About page)
│   ├── contact.html (Contact page)
│   ├── dashboard.html (User dashboard)
│   ├── admin.html (Admin panel)
│   ├── js/
│   │   └── enhanced_features.js
│   ├── css/
│   │   └── styles.css
│   └── assets/
│       ├── images/
│       └── uploads/
├── backend/
│   ├── server.js
│   ├── package.json
│   ├── .env
│   ├── routes/
│   │   ├── auth.js
│   │   ├── properties.js
│   │   ├── areas.js
│   │   ├── users.js
│   │   ├── inquiries.js
│   │   ├── favorites.js
│   │   ├── reviews.js
│   │   ├── analytics.js
│   │   └── admin.js
│   ├── middleware/
│   │   ├── auth.js
│   │   ├── upload.js
│   │   └── validation.js
│   └── utils/
│       ├── email.js
│       ├── imageProcessor.js
│       └── helpers.js
└── database/
    ├── schema.sql
    ├── sample_data.sql
    └── migrations/
```

## Installation & Setup

### Prerequisites
- Node.js (v16+ recommended)
- MySQL (v8+ recommended)
- Git

### 1. Clone the Repository
```bash
git clone https://github.com/your-username/nairobiHomes-platform.git
cd nairobiHomes-platform
```

### 2. Database Setup
```bash
# Login to MySQL
mysql -u root -p

# Create database
CREATE DATABASE nairobihomes;
USE nairobihomes;

# Import schema
SOURCE database/schema.sql;

# Import sample data (optional)
SOURCE database/sample_data.sql;
```

### 3. Backend Setup
```bash
cd backend
npm install

# Create .env file
cp .env.example .env

# Edit .env with your configuration
nano .env
```

### 4. Environment Variables (.env)
```env
NODE_ENV=development
PORT=5000

# Database Configuration
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=nairobihomes

# JWT Configuration
JWT_SECRET=your_super_secret_jwt_key_here_make_it_long_and_complex
JWT_EXPIRE=24h

# Email Configuration (Gmail example)
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USER=your_email@gmail.com
EMAIL_PASS=your_app_password

# Frontend URL
FRONTEND_URL=http://localhost:3000

# File Upload Configuration
UPLOAD_PATH=./uploads
MAX_FILE_SIZE=5242880
```

### 5. Start the Backend Server
```bash
# Development mode
npm run dev

# Production mode
npm start
```

### 6. Frontend Setup
```bash
# Install a simple HTTP server (if you don't have one)
npm install -g http-server

# Navigate to frontend directory
cd ../frontend

# Start the frontend server
http-server -p 3000
```

### 7. Access the Application
- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000
- **API Documentation**: http://localhost:5000/api-docs (if implemented)

## API Endpoints

### Authentication
- `POST /api/auth/register` - User registration
- `POST /api/auth/login` - User login
- `POST /api/auth/logout` - User logout
- `GET /api/auth/me` - Get current user

### Properties
- `GET /api/properties` - Get all properties (with filters)
- `GET /api/properties/:id` - Get single property
- `POST /api/properties` - Create new property (auth required)
- `PUT /api/properties/:id` - Update property (auth required)
- `DELETE /api/properties/:id` - Delete property (auth required)

### Areas
- `GET /api/areas` - Get all areas
- `GET /api/areas/:id` - Get single area
- `POST /api/areas` - Create area (admin only)
- `PUT /api/areas/:id` - Update area (admin only)

### User Features
- `POST /api/favorites/toggle` - Toggle property favorite
- `GET /api/favorites` - Get user favorites
- `POST /api/inquiries` - Send property inquiry
- `GET /api/inquiries` - Get user inquiries
- `POST /api/reviews` - Add property review

### Admin
- `GET /api/admin/dashboard` - Admin dashboard stats
- `GET /api/admin/users` - Manage users
- `GET /api/admin/properties` - Manage all properties
- `GET /api/admin/analytics` - Platform analytics

## Database Schema Highlights

### Core Tables
1. **users** - User management with roles
2. **properties** - Comprehensive property data
3. **areas** - Nairobi neighborhoods with ratings
4. **property_images** - Image management
5. **user_favorites** - User saved properties
6. **property_inquiries** - Contact inquiries
7. **reviews** - Property reviews and ratings
8. **financing_options** - Mortgage information

### Key Features
- **Spatial indexing** for location-based queries
- **Full-text search** on property descriptions
- **JSON columns** for flexible data storage
- **Comprehensive indexing** for performance
- **Foreign key constraints** for data integrity

## Deployment Options

### 1. Traditional VPS/Server Deployment
```bash
# Install PM2 for process management
npm install -g pm2

# Start application with PM2
pm2 start server.js --name "nairobihomes-api"
pm2 startup
pm2 save

# Setup Nginx as reverse proxy
# Install certbot for SSL certificates
```

### 2. Docker Deployment
```dockerfile
# Dockerfile for backend
FROM node:16-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
EXPOSE 5000
CMD ["node", "server.js"]
```

### 3. Cloud Deployment (AWS/Heroku/DigitalOcean)
- **Database**: AWS RDS MySQL / PlanetScale / Heroku Postgres
- **Backend**: AWS EC2 / Heroku / DigitalOcean App Platform
- **Frontend**: AWS S3 + CloudFront / Netlify / Vercel
- **File Storage**: AWS S3 / Cloudinary

## Production Optimizations

### Performance
- **Database connection pooling**
- **Redis caching** for frequent queries
- **Image optimization** with Sharp
- **CDN** for static assets
- **Gzip compression**

### Security
- **Rate limiting** per IP and user
- **Input validation** and sanitization
- **SQL injection** prevention
- **XSS protection**
- **CORS configuration**
- **Helmet.js** security headers

### Monitoring
- **Winston** for logging
- **New Relic** for APM
- **Sentry** for error tracking
- **Health check** endpoints

## Testing

### Backend Testing
```bash
# Install testing dependencies
npm install --save-dev jest supertest

# Run tests
npm test

# Run tests with coverage
npm run test:coverage
```

### Frontend Testing
```bash
# Install testing tools
npm install --save-dev cypress

# Run E2E tests
npm run cypress:open
```

## Features Implemented

### User Features ✅
- User registration and authentication
- Property search and filtering
- Advanced property details with image galleries
- Favorite properties management
- Property inquiries and contact forms
- User dashboard with saved searches
- Mobile-responsive design

### Admin Features ✅
- Admin dashboard with analytics
- Property management (CRUD)
- User management
- Inquiry management
- Area management
- Content management

### Advanced Features ✅
- Real-time notifications
- Image upload with drag & drop
- Form validation with real-time feedback
- Pagination with efficient queries
- Search with autocomplete
- Email notifications
- Review and rating system
- Mortgage calculator integration

## Browser Support
- Chrome 70+
- Firefox 65+
- Safari 12+
- Edge 79+
- Mobile browsers (iOS Safari, Chrome Mobile)

## Contributing Guidelines

### Code Style
- Use ESLint and Prettier for consistent formatting
- Follow conventional commit messages
- Write comprehensive tests for new features
- Document API changes

### Pull Request Process
1. Fork the repository
2. Create a feature branch
3. Make your changes with tests
4. Update documentation
5. Submit pull request

## License
MIT License - see LICENSE file for details

## Support & Documentation

### API Documentation
- Swagger/OpenAPI documentation available at `/api-docs`
- Postman collection provided in `/docs/postman/`

### Database Documentation
- ER diagrams in `/docs/database/`
- Migration scripts in `/database/migrations/`

### Troubleshooting
Common issues and solutions documented in `/docs/troubleshooting.md`

## Maintenance & Updates

### Regular Tasks
- Database backups (automated recommended)
- Log rotation and cleanup
- Security updates for dependencies
- Performance monitoring and optimization
- User feedback collection and implementation

### Scaling Considerations
- Database read replicas for heavy read workloads
- Load balancing for multiple server instances
- Microservices architecture for large scale
- Caching layers for improved performance

---

**Project Status**: ✅ Complete and Production Ready
**Last Updated**: 2024-07-31
**Version**: 1.0.0
