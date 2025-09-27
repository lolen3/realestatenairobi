
-- Sample Data for NairobiHomes Real Estate Platform
-- This includes comprehensive sample data for all major tables

-- Insert sample property types
INSERT INTO property_types (type_name, description, icon) VALUES
('Apartment', 'Modern residential apartments with shared amenities', 'fas fa-building'),
('House', 'Standalone residential houses with private compounds', 'fas fa-home'),
('Townhouse', 'Multi-story connected homes with shared walls', 'fas fa-house-user'),
('Villa', 'Luxury standalone properties with premium amenities', 'fas fa-crown'),
('Bungalow', 'Single-story homes with spacious layouts', 'fas fa-house'),
('Penthouse', 'Top-floor luxury apartments with premium views', 'fas fa-crown'),
('Studio', 'Compact single-room living spaces', 'fas fa-bed'),
('Duplex', 'Two-level residential units', 'fas fa-layer-group');

-- Insert sample areas (Nairobi neighborhoods)
INSERT INTO areas (name, description, average_price, price_per_sqm, total_properties, available_properties, 
                   safety_rating, amenities_rating, transport_rating, schools_rating, hospitals_rating, 
                   shopping_rating, overall_rating, featured, key_features, nearby_amenities, transport_links) VALUES

('Karen', 'Prestigious residential area known for luxury homes with expansive gardens and proximity to Nairobi National Park. Home to diplomats, expatriates, and affluent locals.', 
 35000000, 85000, 87, 45, 4.8, 4.9, 4.2, 4.9, 4.7, 4.6, 4.7, true,
 '["Gated communities", "Large plot sizes", "International schools", "Shopping centers", "Golf courses"]',
 '["Karen Country Club", "Galleria Shopping Mall", "Karen Hospital", "Brookhouse School", "Nairobi National Park"]',
 '["Karen - CBD matatu route", "Private taxi services", "Uber/Bolt availability"]'),

('Westlands', 'Vibrant commercial and residential hub in the heart of Nairobi with excellent connectivity to the CBD and modern amenities.',
 22000000, 65000, 124, 38, 4.5, 4.8, 4.9, 4.4, 4.6, 4.8, 4.6, true,
 '["CBD proximity", "Commercial hub", "High-rise apartments", "Entertainment venues", "Public transport"]',
 '["Westgate Shopping Mall", "Sarit Centre", "The Mall Westlands", "Aga Khan Hospital", "Westlands Primary"]',
 '["Matatu terminus", "BRT system", "Multiple bus routes", "Easy CBD access"]'),

('Kilimani', 'Trendy residential neighborhood popular with young professionals, featuring tree-lined streets and excellent dining options.',
 18000000, 55000, 156, 42, 4.3, 4.5, 4.6, 4.2, 4.4, 4.5, 4.4, true,
 '["Young professional hub", "Restaurants and bars", "Affordable luxury", "Tree-lined streets", "Central location"]',
 '["Yaya Centre", "The Junction Mall", "Nairobi Hospital", "Kilimani Primary", "Alliance High School"]',
 '["Multiple matatu routes", "Walking distance to CBD", "Uber/Bolt friendly"]'),

('Lavington', 'Upscale residential area with elegant homes, mature trees, and a quiet suburban atmosphere, popular with expatriates.',
 28000000, 70000, 98, 32, 4.6, 4.7, 4.3, 4.8, 4.5, 4.4, 4.6, true,
 '["Expatriate community", "Mature gardens", "Quiet residential", "International schools", "Premium healthcare"]',
 '["Lavington Mall", "Medical Plaza", "Brookhouse School", "German School", "St. Andrews Church"]',
 '["Lavington matatu route", "Private transport", "Easy Westlands access"]'),

('Kileleshwa', 'Sophisticated residential area offering a perfect blend of urban convenience and suburban tranquility.',
 25000000, 62000, 76, 28, 4.4, 4.6, 4.5, 4.5, 4.3, 4.2, 4.4, false,
 '["Mixed development", "Urban convenience", "Suburban feel", "Good schools", "Healthcare facilities"]',
 '["Kileleshwa Shopping Centre", "Westlands nearby", "Medical facilities", "Primary schools"]',
 '["Matatu connectivity", "Walking to Westlands", "Private transport access"]'),

('Runda', 'Exclusive gated community and diplomatic enclave offering maximum security, privacy, and luxury living.',
 45000000, 95000, 64, 28, 4.9, 4.8, 4.0, 4.7, 4.6, 4.1, 4.5, true,
 '["Gated community", "Diplomatic area", "Maximum security", "Large plots", "Ultra-luxury homes"]',
 '["Runda Mall", "Private clubs", "International schools nearby", "Private healthcare"]',
 '["Private transport", "Limited public transport", "Diplomatic security"]'),

('Muthaiga', 'Historic upscale neighborhood with colonial charm, home to the prestigious Muthaiga Country Club and mature gardens.',
 38000000, 82000, 52, 25, 4.7, 4.6, 4.1, 4.8, 4.7, 4.0, 4.5, true,
 '["Historic neighborhood", "Colonial architecture", "Golf course", "Mature gardens", "Exclusive community"]',
 '["Muthaiga Country Club", "Muthaiga Shopping Centre", "Private hospitals", "Elite schools"]',
 '["Private transport preferred", "Limited public transport", "Easy CBD access"]'),

('Spring Valley', 'Quiet residential area with a mix of apartments and houses, popular with middle to upper-middle-class families.',
 20000000, 58000, 89, 35, 4.2, 4.3, 4.4, 4.3, 4.2, 4.3, 4.3, false,
 '["Family-friendly", "Mixed housing", "Quiet streets", "Good schools", "Central location"]',
 '["Spring Valley Shopping Centre", "Health facilities", "Schools", "Recreational facilities"]',
 '["Multiple matatu routes", "Easy connectivity", "Public transport access"]'),

('Gigiri', 'International diplomatic quarter home to the UN headquarters and various embassies, featuring secure residential compounds.',
 32000000, 75000, 41, 18, 4.8, 4.5, 4.2, 4.6, 4.5, 4.1, 4.4, false,
 '["Diplomatic quarter", "UN headquarters", "International community", "High security", "Embassies"]',
 '["UN complex", "Diplomatic facilities", "International schools", "Private clubs"]',
 '["Diplomatic transport", "Private vehicles", "Security protocols"]'),

('Riverside', 'Upmarket area along the Nairobi River featuring modern developments, shopping centers, and recreational facilities.',
 26000000, 68000, 67, 29, 4.5, 4.7, 4.6, 4.4, 4.5, 4.7, 4.5, false,
 '["Riverside location", "Modern developments", "Shopping centers", "Recreational facilities", "Good connectivity"]',
 '["Riverside Drive", "Shopping malls", "Recreational clubs", "Medical facilities"]',
 '["Good road network", "Public transport", "Easy access to CBD"]');

-- Insert sample users
INSERT INTO users (first_name, last_name, email, phone_number, password_hash, user_type, is_verified, preferences) VALUES
('John', 'Kamau', 'john.kamau@gmail.com', '+254701234567', '$2b$10$sample_hash_1', 'seller', true, '{"notifications": true, "email_alerts": true}'),
('Sarah', 'Wanjiku', 'sarah.wanjiku@yahoo.com', '+254702345678', '$2b$10$sample_hash_2', 'buyer', true, '{"max_budget": 25000000, "preferred_areas": ["Kilimani", "Westlands"]}'),
('David', 'Mwangi', 'david.mwangi@gmail.com', '+254703456789', '$2b$10$sample_hash_3', 'agent', true, '{"specialization": "luxury_homes", "areas": ["Karen", "Lavington"]}'),
('Grace', 'Njeri', 'grace.njeri@outlook.com', '+254704567890', '$2b$10$sample_hash_4', 'buyer', true, '{"property_type": "apartment", "bedrooms": 3}'),
('Michael', 'Ochieng', 'michael.ochieng@gmail.com', '+254705678901', '$2b$10$sample_hash_5', 'seller', true, '{"listing_type": "premium"}'),
('Admin', 'User', 'admin@nairobihomes.com', '+254700000000', '$2b$10$sample_hash_admin', 'admin', true, '{"role": "super_admin"}');

-- Insert sample properties
INSERT INTO properties (title, description, property_type_id, area_id, address, price, price_type, bedrooms, bathrooms, 
                       square_meters, plot_size, year_built, property_condition, parking_spaces, garden, swimming_pool,
                       owner_id, agent_id, featured, status, security_features, amenities, nearby_places) VALUES

('Luxury 5-Bedroom Villa in Karen', 
 'Stunning contemporary villa set on 2 acres of beautifully landscaped gardens. Features include a gourmet kitchen, spacious living areas, master suite with walk-in closet, and entertainment areas. Perfect for discerning families seeking luxury and privacy.',
 4, 1, 'Langata Road, Karen', 45000000, 'sale', 5, 4, 450, 8000, 2019, 'excellent', 4, true, true,
 1, 3, true, 'active',
 '["24/7 security", "CCTV cameras", "Electric fence", "Security gates", "Alarm system"]',
 '["Swimming pool", "Garden", "Gym", "Staff quarters", "Generator", "Borehole", "Solar panels"]',
 '["Karen Country Club - 2km", "Galleria Mall - 3km", "Karen Hospital - 1.5km", "Brookhouse School - 2.5km"]'),

('Modern 3-Bedroom Apartment in Westlands',
 'Contemporary apartment in a prime Westlands location with panoramic city views. Features modern finishes, open-plan living, and access to world-class amenities including a rooftop pool and gym.',
 1, 2, 'Ring Road, Westlands', 18500000, 'sale', 3, 2, 160, 0, 2020, 'new', 2, false, false,
 2, null, true, 'active',
 '["Gated community", "24/7 security", "Access control", "CCTV surveillance"]',
 '["Swimming pool", "Gym", "Elevator", "Backup generator", "High-speed internet", "Concierge service"]',
 '["Westgate Mall - 500m", "Sarit Centre - 800m", "CBD - 3km", "Aga Khan Hospital - 1km"]'),

('Spacious 4-Bedroom House in Kilimani',
 'Charming family home in the heart of Kilimani with mature gardens and traditional architecture. Recently renovated with modern amenities while maintaining its classic character.',
 2, 3, 'Argwings Kodhek Road, Kilimani', 22000000, 'sale', 4, 3, 280, 2000, 2015, 'excellent', 3, true, false,
 1, null, false, 'active',
 '["Perimeter wall", "Security lights", "Burglar bars", "Main gate"]',
 '["Garden", "Parking", "Staff quarter", "Storage room", "Modern kitchen"]',
 '["Yaya Centre - 1km", "The Junction - 2km", "Nairobi Hospital - 1.5km"]'),

('Executive Townhouse in Lavington',
 'Elegant 3-bedroom townhouse in a quiet Lavington estate. Features include a private garden, modern kitchen, and proximity to international schools. Perfect for expatriate families.',
 3, 4, 'Hatheru Road, Lavington', 28000000, 'sale', 3, 3, 220, 1200, 2018, 'excellent', 2, true, false,
 5, 3, true, 'active',
 '["Estate security", "Electric fence", "Intercom system", "Visitor parking"]',
 '["Private garden", "Modern kitchen", "Study room", "Domestic staff room", "Covered parking"]',
 '["Lavington Mall - 800m", "German School - 1.2km", "Medical Plaza - 600m"]'),

('Penthouse Apartment with City Views',
 'Luxurious penthouse apartment offering breathtaking views of Nairobi skyline. Features include premium finishes, spacious terraces, and access to exclusive amenities.',
 6, 2, 'Parklands Road, Westlands', 35000000, 'sale', 4, 3, 300, 0, 2021, 'new', 2, false, true,
 1, 3, true, 'active',
 '["Penthouse security", "Private elevator", "CCTV", "24/7 concierge"]',
 '["Rooftop pool", "Private terraces", "Home theater", "Wine cellar", "Smart home system"]',
 '["Westgate Mall - 300m", "CBD views", "Uhuru Park views", "Premium dining nearby"]'),

('Affordable 2-Bedroom in Spring Valley',
 'Cozy 2-bedroom apartment perfect for young professionals or small families. Located in a secure estate with good connectivity to major business districts.',
 1, 8, 'General Mathenge Road, Spring Valley', 12500000, 'sale', 2, 2, 120, 0, 2017, 'good', 1, false, false,
 2, null, false, 'active',
 '["Estate security", "Controlled access", "Security patrol"]',
 '["Communal garden", "Parking", "Water backup", "Generator backup"]',
 '["Spring Valley Shopping - 500m", "Easy matatu access", "Schools nearby"]'),

('Riverside Drive Luxury Home',
 'Magnificent 6-bedroom home along the scenic Riverside Drive. Features include a private gym, wine cellar, and beautifully landscaped grounds with river frontage.',
 2, 10, 'Riverside Drive', 55000000, 'sale', 6, 5, 550, 5000, 2020, 'new', 5, true, true,
 5, 3, true, 'active',
 '["Private security", "CCTV system", "Electric fence", "Secure compound"]',
 '["River frontage", "Private gym", "Wine cellar", "Home office", "Guest wing", "Staff quarters"]',
 '["Riverside shopping", "CBD - 5km", "Westlands - 3km", "Premium restaurants"]'),

('Kileleshwa Family Home',
 'Well-maintained 4-bedroom family home in quiet Kileleshwa neighborhood. Features include a large compound, mature trees, and excellent security.',
 2, 5, 'Mwanzi Road, Kileleshwa', 24500000, 'sale', 4, 3, 250, 1800, 2016, 'good', 3, true, false,
 1, null, false, 'active',
 '["Perimeter wall", "Electric gate", "Security lights", "Alarm system"]',
 '["Large compound", "Mature trees", "Modern kitchen", "Study room", "Domestic staff room"]',
 '["Easy Westlands access", "Good schools nearby", "Shopping centers"]');

-- Insert sample property images
INSERT INTO property_images (property_id, image_url, alt_text, is_primary, image_type, sort_order) VALUES
(1, 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=800', 'Karen Villa Exterior', true, 'exterior', 1),
(1, 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800', 'Karen Villa Living Room', false, 'living_room', 2),
(1, 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800', 'Karen Villa Kitchen', false, 'kitchen', 3),
(1, 'https://images.unsplash.com/photo-1571508601891-ca5e7a713859?w=800', 'Karen Villa Garden', false, 'garden', 4),

(2, 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=800', 'Westlands Apartment Exterior', true, 'exterior', 1),
(2, 'https://images.unsplash.com/photo-1556020685-ae41abfc9365?w=800', 'Westlands Apartment Interior', false, 'interior', 2),
(2, 'https://images.unsplash.com/photo-1560448204-603b3fc33ddc?w=800', 'Westlands Apartment Kitchen', false, 'kitchen', 3),

(3, 'https://images.unsplash.com/photo-1575517111478-7f6afd0973db?w=800', 'Kilimani House Exterior', true, 'exterior', 1),
(3, 'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800', 'Kilimani House Living Room', false, 'living_room', 2),

(4, 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800', 'Lavington Townhouse', true, 'exterior', 1),
(4, 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?w=800', 'Lavington Townhouse Kitchen', false, 'kitchen', 2);

-- Insert sample financing options
INSERT INTO financing_options (bank_name, product_name, interest_rate, max_loan_amount, max_loan_to_value, 
                              min_deposit_percentage, loan_term_years, processing_fee, features, eligibility_criteria, contact_info) VALUES

('KCB Bank', 'Home Advantage Mortgage', 12.5, 50000000, 90.0, 10.0, 25, 50000,
 '["Flexible repayment", "No penalties for early repayment", "Life insurance cover", "Free legal fees"]',
 '["Minimum age 21 years", "Maximum age 65 years", "Stable income for 2+ years", "Good credit history"]',
 '{"phone": "+254711087000", "email": "mortgage@kcbgroup.com", "website": "www.kcbgroup.com"}'),

('Equity Bank', 'Equity Home Loans', 13.0, 40000000, 85.0, 15.0, 20, 75000,
 '["Quick processing", "Competitive rates", "Flexible terms", "Insurance packages"]',
 '["Age 21-60 years", "Regular income", "Good credit score", "Property valuation required"]',
 '{"phone": "+254763063000", "email": "info@equitybank.co.ke", "website": "www.equitybank.co.ke"}'),

('Standard Chartered', 'HomeFlex Mortgage', 11.8, 60000000, 95.0, 5.0, 30, 60000,
 '["Low deposit option", "Flexible payment dates", "Free property valuation", "Mortgage protection"]',
 '["Minimum income KES 100,000", "Clean credit record", "Age 25-65 years", "Kenyan citizen or resident"]',
 '{"phone": "+254329263000", "email": "ke.service@sc.com", "website": "www.sc.com/ke"}'),

('NCBA Bank', 'Dream Home Mortgage', 12.8, 45000000, 90.0, 10.0, 25, 55000,
 '["Construction loans available", "Bridging finance", "Top-up facilities", "Mortgage insurance"]',
 '["Stable employment", "Good credit history", "Property insurance required", "Age limits 21-65"]',
 '{"phone": "+254711056000", "email": "contactcentre@ncbagroup.com", "website": "www.ncbagroup.com"}');

-- Insert sample contact messages
INSERT INTO contact_messages (name, email, phone, subject, message, area_of_interest, message_type) VALUES
('Peter Mbugua', 'peter.mbugua@gmail.com', '+254712345678', 'Property Inquiry', 'I am interested in 3-4 bedroom houses in Karen or Lavington. My budget is around KES 30-35 million. Please contact me.', 'Karen', 'property_inquiry'),
('Lucy Nyong', 'lucy.nyong@yahoo.com', '+254723456789', 'Viewing Request', 'Would like to schedule a viewing for the Westlands apartment listed for KES 18.5M. Available this weekend.', 'Westlands', 'property_inquiry'),
('James Omondi', 'james.omondi@outlook.com', '+254734567890', 'General Inquiry', 'What are the current market trends for properties in Kilimani? Looking to invest in the area.', 'Kilimani', 'general');

-- Insert sample reviews
INSERT INTO reviews (property_id, user_id, rating, title, review_text, pros, cons, would_recommend, status) VALUES
(1, 2, 5, 'Exceptional Luxury Villa', 'This Karen villa exceeded all expectations. The attention to detail in the design and the quality of finishes is outstanding. The garden is beautifully maintained and the security is top-notch.', 'Excellent security, Beautiful garden, High-quality finishes, Great location', 'Price is premium, Maintenance costs can be high', true, 'approved'),
(2, 4, 4, 'Great City Apartment', 'Perfect location in Westlands with easy access to everything. The apartment is modern and well-designed. Building amenities are excellent.', 'Prime location, Modern design, Great amenities, Good value', 'Limited parking, Can be noisy during peak hours', true, 'approved'),
(3, 2, 4, 'Solid Family Home', 'Great family home in Kilimani. Spacious rooms and a nice garden for kids to play. The neighborhood is quiet and safe.', 'Family-friendly, Good space, Safe neighborhood, Well-maintained', 'Could use some modern updates, Kitchen is a bit dated', true, 'approved');

-- Insert sample saved searches
INSERT INTO saved_searches (user_id, search_name, search_criteria, email_alerts, alert_frequency) VALUES
(2, 'Westlands 3BR Under 20M', '{"area": "Westlands", "bedrooms": 3, "max_price": 20000000, "property_type": "apartment"}', true, 'weekly'),
(4, 'Karen Houses', '{"area": "Karen", "property_type": "house", "min_bedrooms": 4, "max_price": 40000000}', true, 'daily'),
(2, 'Investment Properties', '{"max_price": 15000000, "property_type": "apartment", "purpose": "investment"}', false, 'weekly');

-- Insert sample articles
INSERT INTO articles (title, slug, content, excerpt, author_id, category, status, featured, published_at) VALUES
('Nairobi Real Estate Market Outlook 2024', 'nairobi-real-estate-outlook-2024',
 'The Nairobi real estate market continues to show resilience despite global economic challenges. Key areas like Karen, Westlands, and Kilimani are experiencing steady demand...', 
 'Analysis of the current Nairobi real estate market trends and predictions for 2024, covering key residential areas and price movements.',
 6, 'market_news', 'published', true, '2024-01-15 10:00:00'),

('Complete Guide to Buying Your First Home in Nairobi', 'first-home-buying-guide-nairobi',
 'Buying your first home in Nairobi can be overwhelming, but with the right guidance, it becomes an exciting journey. Here is your comprehensive guide...',
 'Step-by-step guide for first-time home buyers in Nairobi, covering budgeting, location selection, financing, and legal processes.',
 6, 'buying_guide', 'published', true, '2024-01-10 14:30:00'),

('Karen vs Lavington: Which Area is Right for You?', 'karen-vs-lavington-comparison',
 'Two of Nairobi most prestigious neighborhoods, Karen and Lavington, each offer unique advantages for luxury home buyers. This detailed comparison...',
 'Comprehensive comparison between Karen and Lavington neighborhoods, analyzing amenities, prices, lifestyle, and investment potential.',
 6, 'area_guide', 'published', false, '2024-01-05 09:15:00');
