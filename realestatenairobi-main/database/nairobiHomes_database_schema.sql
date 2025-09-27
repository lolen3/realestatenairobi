
-- NairobiHomes Premium Real Estate Platform Database Schema
-- Comprehensive database structure for property management in Nairobi

-- Users table for authentication and user management
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone_number VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    user_type ENUM('buyer', 'seller', 'agent', 'admin') DEFAULT 'buyer',
    profile_image VARCHAR(500),
    date_of_birth DATE,
    gender ENUM('male', 'female', 'other'),
    occupation VARCHAR(100),
    annual_income DECIMAL(15,2),
    is_verified BOOLEAN DEFAULT FALSE,
    verification_token VARCHAR(255),
    reset_token VARCHAR(255),
    reset_token_expires DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    preferences JSON,
    INDEX idx_email (email),
    INDEX idx_phone (phone_number),
    INDEX idx_user_type (user_type)
);

-- Areas/Neighborhoods table
CREATE TABLE areas (
    area_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    location_coordinates POINT,
    average_price DECIMAL(15,2),
    price_per_sqm DECIMAL(10,2),
    total_properties INT DEFAULT 0,
    available_properties INT DEFAULT 0,
    area_type ENUM('residential', 'commercial', 'mixed') DEFAULT 'residential',
    safety_rating DECIMAL(3,2) DEFAULT 0.00,
    amenities_rating DECIMAL(3,2) DEFAULT 0.00,
    transport_rating DECIMAL(3,2) DEFAULT 0.00,
    schools_rating DECIMAL(3,2) DEFAULT 0.00,
    hospitals_rating DECIMAL(3,2) DEFAULT 0.00,
    shopping_rating DECIMAL(3,2) DEFAULT 0.00,
    overall_rating DECIMAL(3,2) DEFAULT 0.00,
    featured BOOLEAN DEFAULT FALSE,
    area_image VARCHAR(500),
    gallery JSON,
    key_features JSON,
    nearby_amenities JSON,
    transport_links JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_name (name),
    INDEX idx_featured (featured),
    SPATIAL INDEX idx_location (location_coordinates)
);

-- Property types table
CREATE TABLE property_types (
    type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    icon VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Properties table - main property listings
CREATE TABLE properties (
    property_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    property_type_id INT,
    area_id INT NOT NULL,
    address TEXT NOT NULL,
    location_coordinates POINT,
    price DECIMAL(15,2) NOT NULL,
    price_type ENUM('sale', 'rent') NOT NULL,
    currency VARCHAR(10) DEFAULT 'KES',
    bedrooms INT NOT NULL,
    bathrooms INT NOT NULL,
    square_meters INT NOT NULL,
    plot_size INT,
    year_built YEAR,
    property_condition ENUM('new', 'excellent', 'good', 'fair', 'needs_renovation') DEFAULT 'good',
    furnishing_status ENUM('furnished', 'semi_furnished', 'unfurnished') DEFAULT 'unfurnished',
    parking_spaces INT DEFAULT 0,
    floors INT DEFAULT 1,
    floor_number INT,
    balcony BOOLEAN DEFAULT FALSE,
    garden BOOLEAN DEFAULT FALSE,
    swimming_pool BOOLEAN DEFAULT FALSE,
    security_features JSON,
    amenities JSON,
    nearby_places JSON,
    owner_id INT NOT NULL,
    agent_id INT,
    listing_type ENUM('owner', 'agent') DEFAULT 'owner',
    status ENUM('active', 'sold', 'rented', 'pending', 'inactive') DEFAULT 'active',
    featured BOOLEAN DEFAULT FALSE,
    priority_level INT DEFAULT 0,
    views_count INT DEFAULT 0,
    inquiries_count INT DEFAULT 0,
    favorites_count INT DEFAULT 0,
    virtual_tour_url VARCHAR(500),
    video_url VARCHAR(500),
    documents JSON,
    listing_expires_at DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    published_at TIMESTAMP,

    FOREIGN KEY (property_type_id) REFERENCES property_types(type_id),
    FOREIGN KEY (area_id) REFERENCES areas(area_id),
    FOREIGN KEY (owner_id) REFERENCES users(user_id),
    FOREIGN KEY (agent_id) REFERENCES users(user_id),

    INDEX idx_price (price),
    INDEX idx_bedrooms (bedrooms),
    INDEX idx_area (area_id),
    INDEX idx_status (status),
    INDEX idx_featured (featured),
    INDEX idx_property_type (property_type_id),
    INDEX idx_owner (owner_id),
    INDEX idx_agent (agent_id),
    SPATIAL INDEX idx_location (location_coordinates),
    FULLTEXT INDEX idx_search (title, description)
);

-- Property images table
CREATE TABLE property_images (
    image_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255),
    is_primary BOOLEAN DEFAULT FALSE,
    image_type ENUM('exterior', 'interior', 'kitchen', 'bedroom', 'bathroom', 'living_room', 'garden', 'other') DEFAULT 'other',
    sort_order INT DEFAULT 0,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    INDEX idx_property (property_id),
    INDEX idx_primary (is_primary)
);

-- User favorites table
CREATE TABLE user_favorites (
    favorite_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    property_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    UNIQUE KEY unique_favorite (user_id, property_id),
    INDEX idx_user (user_id),
    INDEX idx_property (property_id)
);

-- Property inquiries table
CREATE TABLE property_inquiries (
    inquiry_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT NOT NULL,
    user_id INT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    message TEXT NOT NULL,
    inquiry_type ENUM('general', 'viewing', 'price', 'financing', 'other') DEFAULT 'general',
    preferred_contact ENUM('email', 'phone', 'both') DEFAULT 'both',
    preferred_time VARCHAR(100),
    status ENUM('new', 'responded', 'scheduled', 'completed', 'closed') DEFAULT 'new',
    response TEXT,
    responded_at TIMESTAMP NULL,
    responded_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    FOREIGN KEY (responded_by) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_property (property_id),
    INDEX idx_user (user_id),
    INDEX idx_status (status)
);

-- Property views tracking table
CREATE TABLE property_views (
    view_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT NOT NULL,
    user_id INT,
    ip_address VARCHAR(45),
    user_agent TEXT,
    referrer VARCHAR(500),
    view_duration INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_property (property_id),
    INDEX idx_user (user_id),
    INDEX idx_date (created_at)
);

-- Saved searches table
CREATE TABLE saved_searches (
    search_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    search_name VARCHAR(100) NOT NULL,
    search_criteria JSON NOT NULL,
    email_alerts BOOLEAN DEFAULT FALSE,
    alert_frequency ENUM('instant', 'daily', 'weekly') DEFAULT 'weekly',
    last_alert_sent TIMESTAMP NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_active (is_active)
);

-- Blog/News articles table
CREATE TABLE articles (
    article_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    content TEXT NOT NULL,
    excerpt TEXT,
    featured_image VARCHAR(500),
    author_id INT NOT NULL,
    category ENUM('market_news', 'buying_guide', 'selling_tips', 'area_guide', 'investment', 'legal') DEFAULT 'market_news',
    tags JSON,
    status ENUM('draft', 'published', 'archived') DEFAULT 'draft',
    views_count INT DEFAULT 0,
    reading_time INT,
    seo_title VARCHAR(255),
    seo_description TEXT,
    featured BOOLEAN DEFAULT FALSE,
    published_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (author_id) REFERENCES users(user_id),
    INDEX idx_status (status),
    INDEX idx_category (category),
    INDEX idx_featured (featured),
    INDEX idx_published (published_at),
    FULLTEXT INDEX idx_content_search (title, content, excerpt)
);

-- Contact messages table
CREATE TABLE contact_messages (
    message_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    subject VARCHAR(255),
    message TEXT NOT NULL,
    area_of_interest VARCHAR(100),
    message_type ENUM('general', 'property_inquiry', 'support', 'complaint', 'suggestion') DEFAULT 'general',
    status ENUM('new', 'read', 'responded', 'resolved', 'archived') DEFAULT 'new',
    response TEXT,
    responded_at TIMESTAMP NULL,
    responded_by INT,
    ip_address VARCHAR(45),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (responded_by) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_status (status),
    INDEX idx_email (email),
    INDEX idx_date (created_at)
);

-- Reviews and ratings table
CREATE TABLE reviews (
    review_id INT PRIMARY KEY AUTO_INCREMENT,
    property_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title VARCHAR(255),
    review_text TEXT,
    pros TEXT,
    cons TEXT,
    would_recommend BOOLEAN,
    verified_stay BOOLEAN DEFAULT FALSE,
    helpful_votes INT DEFAULT 0,
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    admin_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    FOREIGN KEY (property_id) REFERENCES properties(property_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    UNIQUE KEY unique_review (property_id, user_id),
    INDEX idx_property (property_id),
    INDEX idx_user (user_id),
    INDEX idx_rating (rating),
    INDEX idx_status (status)
);

-- Mortgage calculators/financing options
CREATE TABLE financing_options (
    option_id INT PRIMARY KEY AUTO_INCREMENT,
    bank_name VARCHAR(100) NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    interest_rate DECIMAL(5,2) NOT NULL,
    max_loan_amount DECIMAL(15,2),
    max_loan_to_value DECIMAL(5,2),
    min_deposit_percentage DECIMAL(5,2),
    loan_term_years INT,
    processing_fee DECIMAL(10,2),
    features JSON,
    eligibility_criteria JSON,
    contact_info JSON,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_bank (bank_name),
    INDEX idx_active (is_active)
);

-- System settings and configurations
CREATE TABLE settings (
    setting_id INT PRIMARY KEY AUTO_INCREMENT,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value JSON,
    setting_type ENUM('string', 'number', 'boolean', 'json', 'array') DEFAULT 'string',
    description TEXT,
    is_public BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_key (setting_key),
    INDEX idx_public (is_public)
);

-- Analytics and statistics table
CREATE TABLE analytics (
    analytics_id INT PRIMARY KEY AUTO_INCREMENT,
    metric_name VARCHAR(100) NOT NULL,
    metric_value DECIMAL(15,2) NOT NULL,
    metric_type ENUM('counter', 'gauge', 'histogram') DEFAULT 'counter',
    dimensions JSON,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_metric (metric_name),
    INDEX idx_date (recorded_at)
);

-- Email templates table
CREATE TABLE email_templates (
    template_id INT PRIMARY KEY AUTO_INCREMENT,
    template_name VARCHAR(100) UNIQUE NOT NULL,
    subject VARCHAR(255) NOT NULL,
    html_content TEXT NOT NULL,
    text_content TEXT,
    variables JSON,
    category ENUM('welcome', 'property_alert', 'inquiry', 'newsletter', 'system') DEFAULT 'system',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_name (template_name),
    INDEX idx_category (category)
);

-- Notifications table
CREATE TABLE notifications (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('info', 'success', 'warning', 'error') DEFAULT 'info',
    category ENUM('property_alert', 'inquiry', 'system', 'marketing') DEFAULT 'system',
    is_read BOOLEAN DEFAULT FALSE,
    action_url VARCHAR(500),
    metadata JSON,
    expires_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_read (is_read),
    INDEX idx_type (type),
    INDEX idx_created (created_at)
);

-- API access tokens table
CREATE TABLE api_tokens (
    token_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    token_hash VARCHAR(255) UNIQUE NOT NULL,
    token_name VARCHAR(100),
    permissions JSON,
    last_used_at TIMESTAMP NULL,
    expires_at TIMESTAMP NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_hash (token_hash),
    INDEX idx_active (is_active)
);
