
// NairobiHomes Premium Real Estate Platform - Enhanced JavaScript
// Complete interactive features and API integration

// Main application configuration
const APP_CONFIG = {
  API_BASE_URL: 'http://localhost:5000/api',
  ITEMS_PER_PAGE: 12,
  MAX_IMAGE_SIZE: 5 * 1024 * 1024, // 5MB
  SUPPORTED_IMAGE_TYPES: ['image/jpeg', 'image/png', 'image/webp'],
  NAIROBI_COORDS: { lat: -1.286389, lng: 36.817223 }
};

// Utility functions
class Utils {
  static formatPrice(price) {
    return new Intl.NumberFormat('en-KE', {
      style: 'currency',
      currency: 'KES',
      minimumFractionDigits: 0
    }).format(price);
  }

  static formatNumber(number) {
    return new Intl.NumberFormat('en-KE').format(number);
  }

  static timeAgo(date) {
    const now = new Date();
    const diffTime = Math.abs(now - new Date(date));
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays === 1) return '1 day ago';
    if (diffDays < 7) return `${diffDays} days ago`;
    if (diffDays < 30) return `${Math.ceil(diffDays / 7)} weeks ago`;
    if (diffDays < 365) return `${Math.ceil(diffDays / 30)} months ago`;
    return `${Math.ceil(diffDays / 365)} years ago`;
  }

  static debounce(func, delay) {
    let timeoutId;
    return function (...args) {
      clearTimeout(timeoutId);
      timeoutId = setTimeout(() => func.apply(this, args), delay);
    };
  }

  static showNotification(message, type = 'info', duration = 5000) {
    const notification = document.createElement('div');
    notification.className = `fixed top-4 right-4 z-50 p-4 rounded-lg shadow-lg max-w-sm transition-all duration-300 transform translate-x-full`;

    const bgColor = {
      success: 'bg-green-500',
      error: 'bg-red-500',
      warning: 'bg-yellow-500',
      info: 'bg-blue-500'
    }[type];

    notification.className += ` ${bgColor} text-white`;
    notification.innerHTML = `
      <div class="flex items-center justify-between">
        <span>${message}</span>
        <button onclick="this.parentElement.parentElement.remove()" class="ml-4 text-white hover:text-gray-200">
          <i class="fas fa-times"></i>
        </button>
      </div>
    `;

    document.body.appendChild(notification);

    // Animate in
    setTimeout(() => {
      notification.classList.remove('translate-x-full');
    }, 100);

    // Auto remove
    setTimeout(() => {
      notification.classList.add('translate-x-full');
      setTimeout(() => notification.remove(), 300);
    }, duration);
  }

  static validateEmail(email) {
    const re = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
    return re.test(email);
  }

  static validatePhone(phone) {
    const re = /^\+?254[0-9]{9}$|^0[0-9]{9}$/;
    return re.test(phone.replace(/\s+/g, ''));
  }
}

// API service class
class APIService {
  static async request(endpoint, options = {}) {
    const url = `${APP_CONFIG.API_BASE_URL}${endpoint}`;
    const token = localStorage.getItem('authToken');

    const defaultOptions = {
      headers: {
        'Content-Type': 'application/json',
        ...(token && { Authorization: `Bearer ${token}` })
      }
    };

    try {
      const response = await fetch(url, { ...defaultOptions, ...options });
      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.message || 'API request failed');
      }

      return data;
    } catch (error) {
      console.error('API Error:', error);
      throw error;
    }
  }

  static async get(endpoint) {
    return this.request(endpoint);
  }

  static async post(endpoint, data) {
    return this.request(endpoint, {
      method: 'POST',
      body: JSON.stringify(data)
    });
  }

  static async put(endpoint, data) {
    return this.request(endpoint, {
      method: 'PUT',
      body: JSON.stringify(data)
    });
  }

  static async delete(endpoint) {
    return this.request(endpoint, { method: 'DELETE' });
  }
}

// Authentication manager
class AuthManager {
  static isLoggedIn() {
    return !!localStorage.getItem('authToken');
  }

  static getCurrentUser() {
    const userStr = localStorage.getItem('currentUser');
    return userStr ? JSON.parse(userStr) : null;
  }

  static async login(email, password) {
    try {
      const response = await APIService.post('/auth/login', { email, password });

      localStorage.setItem('authToken', response.token);
      localStorage.setItem('currentUser', JSON.stringify(response.user));

      Utils.showNotification('Login successful!', 'success');
      this.updateAuthUI();

      return response;
    } catch (error) {
      Utils.showNotification(error.message, 'error');
      throw error;
    }
  }

  static async register(userData) {
    try {
      const response = await APIService.post('/auth/register', userData);

      localStorage.setItem('authToken', response.token);
      localStorage.setItem('currentUser', JSON.stringify(response.user));

      Utils.showNotification('Registration successful!', 'success');
      this.updateAuthUI();

      return response;
    } catch (error) {
      Utils.showNotification(error.message, 'error');
      throw error;
    }
  }

  static logout() {
    localStorage.removeItem('authToken');
    localStorage.removeItem('currentUser');
    Utils.showNotification('Logged out successfully', 'info');
    this.updateAuthUI();
    window.location.href = '/';
  }

  static updateAuthUI() {
    const authButtons = document.getElementById('auth-buttons');
    const userMenu = document.getElementById('user-menu');

    if (this.isLoggedIn()) {
      if (authButtons) authButtons.classList.add('hidden');
      if (userMenu) userMenu.classList.remove('hidden');
    } else {
      if (authButtons) authButtons.classList.remove('hidden');
      if (userMenu) userMenu.classList.add('hidden');
    }
  }
}

// Property manager
class PropertyManager {
  static currentFilters = {};
  static currentPage = 1;

  static async loadProperties(filters = {}, page = 1) {
    try {
      this.showLoading(true);

      const queryParams = new URLSearchParams({
        page,
        limit: APP_CONFIG.ITEMS_PER_PAGE,
        ...filters
      });

      const response = await APIService.get(`/properties?${queryParams}`);
      this.renderProperties(response.data, response.pagination);
      this.currentFilters = filters;
      this.currentPage = page;
    } catch (error) {
      Utils.showNotification('Failed to load properties', 'error');
    } finally {
      this.showLoading(false);
    }
  }

  static renderProperties(properties, pagination) {
    const container = document.getElementById('properties-grid');
    if (!container) return;

    container.innerHTML = properties.map(property => this.createPropertyCard(property)).join('');
    this.renderPagination(pagination);
  }

  static createPropertyCard(property) {
    const imageUrl = property.primary_image || 'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?w=400&h=300&fit=crop';

    return `
      <div class="property-card bg-white rounded-2xl shadow-lg overflow-hidden">
        <div class="relative">
          <img src="${imageUrl}" alt="${property.title}" class="w-full h-64 object-cover" loading="lazy">
          <div class="absolute top-4 left-4">
            <span class="bg-green-500 text-white px-3 py-1 rounded-full text-sm font-medium">
              For ${property.price_type === 'sale' ? 'Sale' : 'Rent'}
            </span>
          </div>
          <div class="absolute top-4 right-4">
            <button onclick="PropertyManager.toggleFavorite(${property.property_id})" 
                    class="bg-white bg-opacity-90 hover:bg-opacity-100 rounded-full p-2 transition-all">
              <i class="fas fa-heart text-gray-600 hover:text-red-500"></i>
            </button>
          </div>
        </div>
        <div class="p-6">
          <div class="flex justify-between items-start mb-4">
            <div class="flex-1">
              <h3 class="text-xl font-bold text-gray-900 mb-2">${property.title}</h3>
              <p class="text-gray-600 flex items-center">
                <i class="fas fa-map-marker-alt mr-2"></i>${property.area_name}
              </p>
            </div>
            <div class="price-tag">${Utils.formatPrice(property.price)}</div>
          </div>

          <div class="flex items-center space-x-4 mb-4 text-gray-600">
            <span class="flex items-center">
              <i class="fas fa-bed mr-1"></i>${property.bedrooms} Beds
            </span>
            <span class="flex items-center">
              <i class="fas fa-bath mr-1"></i>${property.bathrooms} Baths
            </span>
            <span class="flex items-center">
              <i class="fas fa-ruler-combined mr-1"></i>${property.square_meters} m²
            </span>
          </div>

          <div class="flex flex-wrap gap-2 mb-4">
            ${property.swimming_pool ? '<span class="feature-badge">Swimming Pool</span>' : ''}
            ${property.garden ? '<span class="feature-badge">Garden</span>' : ''}
            ${property.parking_spaces > 0 ? '<span class="feature-badge">Parking</span>' : ''}
          </div>

          <div class="flex justify-between items-center">
            <a href="property-details.html?id=${property.property_id}" 
               class="text-teal-600 hover:text-teal-800 font-medium">View Details</a>
            <button onclick="PropertyManager.showInquiryModal(${property.property_id})" 
                    class="btn-primary text-white px-6 py-2 rounded-lg font-medium">
              <i class="fas fa-phone mr-2"></i>Contact
            </button>
          </div>
        </div>
      </div>
    `;
  }

  static renderPagination(pagination) {
    const container = document.getElementById('pagination');
    if (!container) return;

    const { page, totalPages, hasPrev, hasNext } = pagination;
    const pages = [];

    for (let i = Math.max(1, page - 2); i <= Math.min(totalPages, page + 2); i++) {
      pages.push(i);
    }

    container.innerHTML = `
      <nav class="flex space-x-2">
        <button onclick="PropertyManager.loadProperties(PropertyManager.currentFilters, ${page - 1})" 
                ${!hasPrev ? 'disabled' : ''} 
                class="px-6 py-3 bg-gray-200 text-gray-700 rounded-xl hover:bg-gray-300 disabled:opacity-50 font-medium">
          <i class="fas fa-chevron-left mr-2"></i>Previous
        </button>

        <div class="flex space-x-2">
          ${pages.map(p => `
            <button onclick="PropertyManager.loadProperties(PropertyManager.currentFilters, ${p})" 
                    class="px-4 py-3 ${p === page ? 'bg-teal-600 text-white' : 'bg-gray-200 text-gray-700 hover:bg-gray-300'} rounded-xl font-medium">
              ${p}
            </button>
          `).join('')}
        </div>

        <button onclick="PropertyManager.loadProperties(PropertyManager.currentFilters, ${page + 1})" 
                ${!hasNext ? 'disabled' : ''} 
                class="px-6 py-3 bg-gray-200 text-gray-700 rounded-xl hover:bg-gray-300 disabled:opacity-50 font-medium">
          Next<i class="fas fa-chevron-right ml-2"></i>
        </button>
      </nav>
    `;
  }

  static showLoading(show) {
    const loading = document.getElementById('properties-loading');
    const grid = document.getElementById('properties-grid');

    if (loading) loading.style.display = show ? 'block' : 'none';
    if (grid) grid.style.display = show ? 'none' : 'grid';
  }

  static async toggleFavorite(propertyId) {
    if (!AuthManager.isLoggedIn()) {
      Utils.showNotification('Please login to save favorites', 'warning');
      return;
    }

    try {
      await APIService.post('/favorites/toggle', { propertyId });
      Utils.showNotification('Favorite updated', 'success');
    } catch (error) {
      Utils.showNotification('Failed to update favorite', 'error');
    }
  }

  static showInquiryModal(propertyId) {
    // Create and show inquiry modal
    const modal = document.createElement('div');
    modal.className = 'modal fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50';
    modal.innerHTML = `
      <div class="bg-white rounded-2xl p-8 max-w-md w-full mx-4">
        <h3 class="text-2xl font-bold mb-6">Property Inquiry</h3>
        <form id="inquiry-form">
          <input type="hidden" name="propertyId" value="${propertyId}">
          <div class="mb-4">
            <label class="block text-sm font-bold text-gray-700 mb-2">Name</label>
            <input type="text" name="name" required class="w-full px-4 py-3 border rounded-xl focus:outline-none focus:ring-2 focus:ring-teal-500">
          </div>
          <div class="mb-4">
            <label class="block text-sm font-bold text-gray-700 mb-2">Email</label>
            <input type="email" name="email" required class="w-full px-4 py-3 border rounded-xl focus:outline-none focus:ring-2 focus:ring-teal-500">
          </div>
          <div class="mb-4">
            <label class="block text-sm font-bold text-gray-700 mb-2">Phone</label>
            <input type="tel" name="phone" required class="w-full px-4 py-3 border rounded-xl focus:outline-none focus:ring-2 focus:ring-teal-500">
          </div>
          <div class="mb-6">
            <label class="block text-sm font-bold text-gray-700 mb-2">Message</label>
            <textarea name="message" rows="4" required class="w-full px-4 py-3 border rounded-xl focus:outline-none focus:ring-2 focus:ring-teal-500" 
                      placeholder="I'm interested in this property..."></textarea>
          </div>
          <div class="flex justify-end space-x-4">
            <button type="button" onclick="this.closest('.modal').remove()" 
                    class="px-6 py-3 text-gray-600 hover:text-gray-800">Cancel</button>
            <button type="submit" class="btn-primary text-white px-6 py-3 rounded-xl">Send Inquiry</button>
          </div>
        </form>
      </div>
    `;

    document.body.appendChild(modal);

    // Handle form submission
    modal.querySelector('#inquiry-form').addEventListener('submit', async (e) => {
      e.preventDefault();
      const formData = new FormData(e.target);
      const inquiryData = Object.fromEntries(formData);

      try {
        await APIService.post('/inquiries', inquiryData);
        Utils.showNotification('Inquiry sent successfully!', 'success');
        modal.remove();
      } catch (error) {
        Utils.showNotification('Failed to send inquiry', 'error');
      }
    });
  }
}

// Search functionality
class SearchManager {
  static initSearch() {
    const searchInput = document.getElementById('search-input');
    if (searchInput) {
      searchInput.addEventListener('input', Utils.debounce(this.handleSearch.bind(this), 300));
    }

    // Initialize filters
    this.initFilters();
  }

  static initFilters() {
    const filterElements = [
      'area-filter',
      'price-range-filter',
      'bedrooms-filter',
      'property-type-filter'
    ];

    filterElements.forEach(id => {
      const element = document.getElementById(id);
      if (element) {
        element.addEventListener('change', this.handleFilterChange.bind(this));
      }
    });
  }

  static handleSearch(event) {
    const searchTerm = event.target.value.trim();
    const filters = { ...PropertyManager.currentFilters };

    if (searchTerm) {
      filters.search = searchTerm;
    } else {
      delete filters.search;
    }

    PropertyManager.loadProperties(filters, 1);
  }

  static handleFilterChange() {
    const filters = {};

    const areaFilter = document.getElementById('area-filter');
    if (areaFilter && areaFilter.value) filters.area = areaFilter.value;

    const priceFilter = document.getElementById('price-range-filter');
    if (priceFilter && priceFilter.value) {
      const [min, max] = priceFilter.value.split('-');
      if (min !== '0') filters.priceMin = min;
      if (max && max !== '+') filters.priceMax = max;
    }

    const bedroomsFilter = document.getElementById('bedrooms-filter');
    if (bedroomsFilter && bedroomsFilter.value) filters.bedrooms = bedroomsFilter.value;

    PropertyManager.loadProperties(filters, 1);
  }

  static clearFilters() {
    document.getElementById('area-filter').selectedIndex = 0;
    document.getElementById('price-range-filter').selectedIndex = 0;
    document.getElementById('bedrooms-filter').selectedIndex = 0;

    PropertyManager.loadProperties({}, 1);
  }
}

// Form validation and handling
class FormManager {
  static initForms() {
    const forms = document.querySelectorAll('form[data-validate]');
    forms.forEach(form => {
      form.addEventListener('submit', this.handleFormSubmit.bind(this));
      this.addRealTimeValidation(form);
    });
  }

  static addRealTimeValidation(form) {
    const inputs = form.querySelectorAll('input, textarea, select');
    inputs.forEach(input => {
      input.addEventListener('blur', () => this.validateField(input));
      input.addEventListener('input', () => this.clearFieldError(input));
    });
  }

  static validateField(field) {
    const value = field.value.trim();
    const type = field.type;
    const required = field.hasAttribute('required');

    this.clearFieldError(field);

    if (required && !value) {
      this.showFieldError(field, 'This field is required');
      return false;
    }

    if (value) {
      if (type === 'email' && !Utils.validateEmail(value)) {
        this.showFieldError(field, 'Please enter a valid email address');
        return false;
      }

      if (type === 'tel' && !Utils.validatePhone(value)) {
        this.showFieldError(field, 'Please enter a valid phone number');
        return false;
      }

      const minLength = field.getAttribute('minlength');
      if (minLength && value.length < parseInt(minLength)) {
        this.showFieldError(field, `Minimum ${minLength} characters required`);
        return false;
      }
    }

    return true;
  }

  static showFieldError(field, message) {
    field.classList.add('border-red-500');

    let errorElement = field.parentNode.querySelector('.field-error');
    if (!errorElement) {
      errorElement = document.createElement('p');
      errorElement.className = 'field-error text-red-500 text-sm mt-1';
      field.parentNode.appendChild(errorElement);
    }
    errorElement.textContent = message;
  }

  static clearFieldError(field) {
    field.classList.remove('border-red-500');
    const errorElement = field.parentNode.querySelector('.field-error');
    if (errorElement) {
      errorElement.remove();
    }
  }

  static async handleFormSubmit(event) {
    event.preventDefault();
    const form = event.target;
    const formType = form.getAttribute('data-form-type');

    // Validate all fields
    const inputs = form.querySelectorAll('input, textarea, select');
    let isValid = true;

    inputs.forEach(input => {
      if (!this.validateField(input)) {
        isValid = false;
      }
    });

    if (!isValid) {
      Utils.showNotification('Please correct the errors below', 'error');
      return;
    }

    // Handle different form types
    const formData = new FormData(form);
    const data = Object.fromEntries(formData);

    try {
      switch (formType) {
        case 'login':
          await AuthManager.login(data.email, data.password);
          break;
        case 'register':
          await AuthManager.register(data);
          break;
        case 'contact':
          await APIService.post('/contact', data);
          Utils.showNotification('Message sent successfully!', 'success');
          form.reset();
          break;
        case 'property':
          await APIService.post('/properties', data);
          Utils.showNotification('Property listed successfully!', 'success');
          break;
        default:
          console.warn('Unknown form type:', formType);
      }
    } catch (error) {
      Utils.showNotification(error.message, 'error');
    }
  }
}

// Image handling
class ImageManager {
  static initImageUpload() {
    const uploadAreas = document.querySelectorAll('.image-upload-area');
    uploadAreas.forEach(area => {
      area.addEventListener('dragover', this.handleDragOver.bind(this));
      area.addEventListener('drop', this.handleDrop.bind(this));
      area.addEventListener('click', () => area.querySelector('input[type="file"]').click());
    });
  }

  static handleDragOver(event) {
    event.preventDefault();
    event.currentTarget.classList.add('border-teal-500', 'bg-teal-50');
  }

  static handleDrop(event) {
    event.preventDefault();
    const area = event.currentTarget;
    area.classList.remove('border-teal-500', 'bg-teal-50');

    const files = Array.from(event.dataTransfer.files);
    this.processFiles(files, area);
  }

  static processFiles(files, container) {
    files.forEach(file => {
      if (!APP_CONFIG.SUPPORTED_IMAGE_TYPES.includes(file.type)) {
        Utils.showNotification(`${file.name} is not a supported image format`, 'error');
        return;
      }

      if (file.size > APP_CONFIG.MAX_IMAGE_SIZE) {
        Utils.showNotification(`${file.name} is too large. Max size is 5MB`, 'error');
        return;
      }

      this.createImagePreview(file, container);
    });
  }

  static createImagePreview(file, container) {
    const reader = new FileReader();
    reader.onload = (e) => {
      const preview = document.createElement('div');
      preview.className = 'relative inline-block m-2';
      preview.innerHTML = `
        <img src="${e.target.result}" alt="Preview" class="w-32 h-32 object-cover rounded-lg">
        <button onclick="this.parentElement.remove()" 
                class="absolute -top-2 -right-2 bg-red-500 text-white rounded-full w-6 h-6 flex items-center justify-center text-sm hover:bg-red-600">
          ×
        </button>
      `;

      const previewContainer = container.querySelector('.image-previews') || (() => {
        const div = document.createElement('div');
        div.className = 'image-previews mt-4';
        container.appendChild(div);
        return div;
      })();

      previewContainer.appendChild(preview);
    };
    reader.readAsDataURL(file);
  }
}

// Initialize everything when DOM is loaded
document.addEventListener('DOMContentLoaded', function() {
  // Initialize authentication UI
  AuthManager.updateAuthUI();

  // Initialize search functionality
  SearchManager.initSearch();

  // Initialize forms
  FormManager.initForms();

  // Initialize image uploads
  ImageManager.initImageUpload();

  // Load properties if on properties page
  if (document.getElementById('properties-grid')) {
    PropertyManager.loadProperties();
  }

  // Add smooth scrolling
  document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function (e) {
      e.preventDefault();
      const target = document.querySelector(this.getAttribute('href'));
      if (target) {
        target.scrollIntoView({ behavior: 'smooth' });
      }
    });
  });

  // Add loading states to buttons
  document.addEventListener('click', function(e) {
    const button = e.target.closest('button[type="submit"]');
    if (button) {
      setTimeout(() => {
        button.innerHTML = `
          <i class="fas fa-spinner fa-spin mr-2"></i>
          ${button.textContent.includes('Loading') ? 'Loading...' : button.textContent}
        `;
        button.disabled = true;
      }, 100);
    }
  });
});

// Global functions (for onclick handlers)
window.showSection = function(sectionId) {
  // Hide all sections
  document.querySelectorAll('.section').forEach(section => {
    section.classList.add('hidden');
  });

  // Show selected section
  const targetSection = document.getElementById(sectionId + '-section');
  if (targetSection) {
    targetSection.classList.remove('hidden');
  }

  // Update navigation
  document.querySelectorAll('.nav-link').forEach(link => {
    link.classList.remove('active');
  });

  event.target.classList.add('active');
};

window.searchProperties = function() {
  const searchTerm = document.getElementById('search-input')?.value;
  const area = document.getElementById('area-filter')?.value;
  const priceRange = document.getElementById('price-range-filter')?.value;

  const filters = {};
  if (searchTerm) filters.search = searchTerm;
  if (area) filters.area = area;
  if (priceRange) {
    const [min, max] = priceRange.split('-');
    if (min !== '0') filters.priceMin = min;
    if (max && max !== '+') filters.priceMax = max;
  }

  PropertyManager.loadProperties(filters, 1);
};

window.applyFilters = function() {
  SearchManager.handleFilterChange();
};

window.clearFilters = function() {
  SearchManager.clearFilters();
};

window.filterByArea = function(area) {
  PropertyManager.loadProperties({ area }, 1);
};

window.toggleMobileMenu = function() {
  const mobileMenu = document.getElementById('mobile-menu');
  if (mobileMenu) {
    mobileMenu.classList.toggle('hidden');
  }
};

// Export for potential use in other scripts
if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    Utils,
    APIService,
    AuthManager,
    PropertyManager,
    SearchManager,
    FormManager,
    ImageManager
  };
}
