# BNB Management System - Frontend Integration Guide

## 📋 Overview

This guide provides comprehensive documentation for integrating with the BNB Management System API's advanced features. All endpoints follow RESTful conventions and return consistent JSON responses.

## 🔐 Authentication

All protected endpoints require JWT Bearer token authentication:

```http
Authorization: Bearer YOUR_JWT_TOKEN
```

Get tokens via the authentication endpoints:

```http
POST /api/v1/auth/register
POST /api/v1/auth/login
```

## 🏠 BNB Management Endpoints

### GET /api/v1/bnbs - List Properties with Advanced Filtering

**Purpose**: Retrieve paginated BNB listings with powerful filtering capabilities

**Parameters**:
- `page` (integer, optional): Page number for pagination
- `per_page` (integer, optional): Items per page (default: 15)
- `name` (string, optional): Search by property name
- `location` (string, optional): Filter by location
- `min_price` (float, optional): Minimum price per night
- `max_price` (float, optional): Maximum price per night
- `amenities[]` (array, optional): Filter by amenities (multiple values)
- `min_rating` (float, optional): Minimum average rating
- `availability` (boolean, optional): Filter by availability status
- `check_in` (date, optional): Check-in date for availability
- `check_out` (date, optional): Check-out date for availability

**Example Requests**:

```javascript
// Basic search
fetch('/api/v1/bnbs?name=apartment&location=New York')

// Advanced filtering
fetch('/api/v1/bnbs?min_price=50&max_price=200&amenities[]=wifi&amenities[]=pool&min_rating=4.0')

// Date availability check
fetch('/api/v1/bnbs?check_in=2025-12-01&check_out=2025-12-07&availability=true')
```

**Success Response** (200):
```json
{
  "success": true,
  "message": "BNBs retrieved successfully",
  "data": [
    {
      "id": 1,
      "name": "Downtown Apartment",
      "location": "New York, NY",
      "price_per_night": "150.00",
      "latitude": 40.7128,
      "longitude": -74.0060,
      "amenities": ["wifi", "pool", "parking"],
      "availability": true,
      "average_rating": 4.2,
      "total_reviews": 15,
      "image_url": "https://res.cloudinary.com/demo/image/upload/sample.jpg"
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 5,
    "per_page": 15,
    "total": 75
  }
}
```

### GET /api/v1/bnbs/search/nearby - Geolocation Search

**Purpose**: Find properties within a specific radius of coordinates (perfect for map integration)

**Parameters**:
- `latitude` (float, required): Center latitude
- `longitude` (float, required): Center longitude
- `radius` (float, optional): Search radius in kilometers (default: 10)
- All standard filtering parameters also apply

**Example Request**:
```javascript
fetch('/api/v1/bnbs/search/nearby?latitude=40.7128&longitude=-74.0060&radius=5&min_price=100')
```

**Success Response** (200):
```json
{
  "success": true,
  "message": "Nearby BNBs retrieved successfully",
  "data": [
    {
      "id": 1,
      "name": "Downtown Apartment",
      "latitude": 40.7128,
      "longitude": -74.0060,
      "distance": 2.5,
      "price_per_night": "150.00",
      "average_rating": 4.2
    }
  ],
  "search_params": {
    "center_lat": 40.7128,
    "center_lng": -74.0060,
    "radius_km": 5
  }
}
```

### GET /api/v1/bnbs/search/map - Map View Data

**Purpose**: Optimized endpoint for map clustering and markers

**Example Request**:
```javascript
fetch('/api/v1/bnbs/search/map?min_price=50&max_price=300')
```

**Success Response** (200):
```json
{
  "success": true,
  "message": "Map data retrieved successfully",
  "data": {
    "properties": [
      {
        "id": 1,
        "name": "Downtown Apartment",
        "latitude": 40.7128,
        "longitude": -74.0060,
        "price_per_night": "150.00",
        "average_rating": 4.2
      }
    ],
    "bounds": {
      "north": 40.8,
      "south": 40.6,
      "east": -73.9,
      "west": -74.1
    }
  }
}
```

## ⭐ Review System Endpoints

### GET /api/v1/bnbs/{id}/reviews - Get Property Reviews (Public)

**Purpose**: Retrieve paginated reviews for a specific property

**Example Request**:
```javascript
fetch('/api/v1/bnbs/1/reviews?page=1')
```

**Success Response** (200):
```json
{
  "success": true,
  "message": "Reviews retrieved successfully",
  "data": [
    {
      "id": 1,
      "rating": 5,
      "comment": "Amazing property! Clean and comfortable.",
      "stay_date": "2025-08-15T00:00:00.000000Z",
      "created_at": "2025-09-08T10:00:00.000000Z",
      "user": {
        "id": 1,
        "name": "John Doe"
      }
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 3,
    "per_page": 15,
    "total": 42,
    "bnb_info": {
      "id": 1,
      "name": "Downtown Apartment",
      "average_rating": 4.2,
      "total_reviews": 42
    }
  }
}
```

### POST /api/v1/bnbs/{id}/reviews - Create Review (Authenticated)

**Purpose**: Submit a review for a property

**Authentication**: Required

**Request Body**:
```json
{
  "rating": 5,
  "comment": "Amazing property! Clean and comfortable.",
  "stay_date": "2025-08-15",
  "feedback_categories": ["cleanliness", "communication"]
}
```

**Success Response** (201):
```json
{
  "success": true,
  "message": "Review created successfully",
  "data": {
    "id": 1,
    "rating": 5,
    "comment": "Amazing property! Clean and comfortable.",
    "user": {
      "id": 1,
      "name": "John Doe"
    }
  }
}
```

**Error Responses**:
- **422 Duplicate Review**:
```json
{
  "success": false,
  "message": "You have already reviewed this BNB"
}
```

### PUT /api/v1/reviews/{review} - Update Review (Authenticated)

**Purpose**: Update an existing review (only owner can update)

**Authentication**: Required

**Request Body**:
```json
{
  "rating": 4,
  "comment": "Updated review content"
}
```

## 🎫 Support Ticket System Endpoints

### GET /api/v1/support/tickets - List User Tickets (Authenticated)

**Purpose**: Get paginated list of user's support tickets

**Authentication**: Required

**Parameters**:
- `status` (string, optional): Filter by status (`open`, `in_progress`, `resolved`, `closed`)
- `priority` (string, optional): Filter by priority (`low`, `medium`, `high`, `urgent`)

**Example Request**:
```javascript
fetch('/api/v1/support/tickets?status=open&priority=high', {
  headers: {
    'Authorization': 'Bearer ' + token,
    'Accept': 'application/json'
  }
})
```

**Success Response** (200):
```json
{
  "success": true,
  "message": "Support tickets retrieved successfully",
  "data": [
    {
      "id": 1,
      "ticket_number": "TKT-68BE5273E3447",
      "subject": "Login Issue",
      "message": "I'm having trouble accessing my account",
      "status": "open",
      "priority": "high",
      "category": "technical",
      "created_at": "2025-09-08T10:00:00.000000Z",
      "user": {
        "id": 1,
        "name": "John Doe"
      }
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 2,
    "per_page": 15,
    "total": 23
  }
}
```

### POST /api/v1/support/tickets - Create Support Ticket (Authenticated)

**Purpose**: Create a new support ticket with auto-generated ticket number

**Authentication**: Required

**Request Body**:
```json
{
  "subject": "Login Issue",
  "message": "I'm having trouble accessing my account",
  "priority": "high",
  "category": "technical",
  "attachments": ["https://example.com/screenshot.jpg"]
}
```

**Field Validation**:
- `subject`: Required, max 255 characters
- `message`: Required, max 2000 characters
- `priority`: Optional, enum: `low`, `medium`, `high`, `urgent` (default: `medium`)
- `category`: Optional, enum: `technical`, `billing`, `general`, `booking`, `account` (default: `general`)
- `attachments`: Optional array, max 5 items, URLs only

**Success Response** (201):
```json
{
  "success": true,
  "message": "Support ticket created successfully",
  "data": {
    "id": 1,
    "ticket_number": "TKT-68BE5273E3447",
    "subject": "Login Issue",
    "message": "I'm having trouble accessing my account",
    "status": "open",
    "priority": "high",
    "category": "technical",
    "user": {
      "id": 1,
      "name": "John Doe"
    }
  }
}
```

### GET /api/v1/support/tickets/{ticket} - View Specific Ticket (Authenticated)

**Purpose**: Get details of a specific support ticket

**Authentication**: Required (must be ticket owner or admin)

**Success Response** (200):
```json
{
  "success": true,
  "message": "Support ticket retrieved successfully",
  "data": {
    "id": 1,
    "ticket_number": "TKT-68BE5273E3447",
    "subject": "Login Issue",
    "message": "I'm having trouble accessing my account",
    "status": "open",
    "priority": "high",
    "category": "technical",
    "attachments": ["https://example.com/file.jpg"],
    "resolved_at": null,
    "created_at": "2025-09-08T10:00:00.000000Z",
    "updated_at": "2025-09-08T10:00:00.000000Z"
  }
}
```

**Error Response** (403):
```json
{
  "success": false,
  "message": "Unauthorized to view this ticket"
}
```

### PATCH /api/v1/support/tickets/{ticket} - Update Ticket (Authenticated)

**Purpose**: Update ticket with additional information or close it

**Authentication**: Required (must be ticket owner)

**Request Body**:
```json
{
  "message": "Additional information about the issue",
  "priority": "urgent",
  "status": "closed"
}
```

**Note**: Users can only update `message`, `priority`, and `status` (`open`/`closed` only). Setting status to `closed` automatically sets `resolved_at`.

## 📅 Availability & Calendar Endpoints

### GET /api/v1/bnbs/{bnb}/availability - Get Availability Calendar (Public)

**Purpose**: Get availability calendar for a date range

**Parameters**:
- `start_date` (date, required): Start date (YYYY-MM-DD)
- `end_date` (date, required): End date (YYYY-MM-DD)

**Example Request**:
```javascript
fetch('/api/v1/bnbs/1/availability?start_date=2025-12-01&end_date=2025-12-31')
```

**Success Response** (200):
```json
{
  "success": true,
  "message": "Availability calendar retrieved successfully",
  "data": {
    "bnb": {
      "id": 1,
      "name": "Downtown Apartment",
      "default_price": "150.00",
      "default_availability": true
    },
    "calendar": [
      {
        "date": "2025-12-01",
        "is_available": true,
        "price_override": null,
        "effective_price": "150.00"
      },
      {
        "date": "2025-12-25",
        "is_available": true,
        "price_override": "200.00",
        "effective_price": "200.00"
      }
    ]
  }
}
```

### POST /api/v1/bnbs/{bnb}/availability/check - Check Availability (Public)

**Purpose**: Check availability and get pricing for specific date range

**Request Body**:
```json
{
  "check_in": "2025-12-01",
  "check_out": "2025-12-07"
}
```

**Success Response** (200):
```json
{
  "success": true,
  "message": "Availability checked successfully",
  "data": {
    "is_available": true,
    "check_in": "2025-12-01",
    "check_out": "2025-12-07",
    "nights": 6,
    "total_price": 900.00,
    "average_price_per_night": 150.00,
    "price_breakdown": [
      {
        "date": "2025-12-01",
        "price": 150.00
      },
      {
        "date": "2025-12-02",
        "price": 150.00
      }
    ]
  }
}
```

### PATCH /api/v1/bnbs/{bnb}/availability/update - Update Availability (Authenticated)

**Purpose**: Update availability and pricing for specific dates (property owners)

**Authentication**: Required

**Request Body**:
```json
{
  "dates": [
    {
      "date": "2025-12-25",
      "is_available": true,
      "price_override": 200.00
    },
    {
      "date": "2025-12-26",
      "is_available": false,
      "price_override": null
    }
  ]
}
```

**Success Response** (200):
```json
{
  "success": true,
  "message": "Availability updated successfully",
  "data": [
    {
      "date": "2025-12-25",
      "is_available": true,
      "price_override": 200.00,
      "effective_price": 200.00
    }
  ]
}
```

### POST /api/v1/bnbs/{bnb}/availability/block - Block Dates (Authenticated)

**Purpose**: Block multiple dates at once

**Authentication**: Required

**Request Body**:
```json
{
  "start_date": "2025-12-24",
  "end_date": "2025-12-26",
  "reason": "Holiday period - not available"
}
```

## 📧 Notification Endpoints

### GET /api/v1/notifications - Get User Notifications (Authenticated)

**Purpose**: Retrieve user's notifications

**Authentication**: Required

**Success Response** (200):
```json
{
  "success": true,
  "data": {
    "data": [
      {
        "id": 1,
        "title": "New Review",
        "message": "You received a new review",
        "is_read": false,
        "created_at": "2025-09-08T10:00:00.000000Z"
      }
    ]
  }
}
```

### PATCH /api/v1/notifications/{id}/mark-read - Mark as Read (Authenticated)

**Purpose**: Mark a notification as read

**Authentication**: Required

**Success Response** (200):
```json
{
  "success": true,
  "message": "Notification marked as read"
}
```

## 📊 Analytics Endpoints

### GET /api/v1/dashboard/analytics - User Dashboard (Authenticated)

**Purpose**: Get analytics data for user dashboard

**Authentication**: Required

**Success Response** (200):
```json
{
  "success": true,
  "message": "Analytics retrieved successfully",
  "data": {
    "total_properties": 5,
    "total_views": 150,
    "total_bookings": 12,
    "total_revenue": 1800.00,
    "average_rating": 4.2
  }
}
```

### GET /api/v1/bnbs/{id}/analytics - Property Analytics (Authenticated)

**Purpose**: Get analytics for a specific property

**Authentication**: Required

**Success Response** (200):
```json
{
  "success": true,
  "message": "Property analytics retrieved successfully",
  "data": {
    "property_id": 1,
    "total_views": 45,
    "total_bookings": 8,
    "revenue": 1200.00,
    "average_rating": 4.5,
    "views_this_month": 12
  }
}
```

## 🚨 Error Handling

### Standard Error Response Format

All endpoints return errors in this format:

```json
{
  "success": false,
  "message": "Error description",
  "errors": {
    "field_name": ["Specific field error message"]
  }
}
```

### Common HTTP Status Codes

- **200 OK**: Request successful
- **201 Created**: Resource created successfully
- **400 Bad Request**: Invalid request parameters
- **401 Unauthorized**: Authentication required or invalid token
- **403 Forbidden**: Access denied (insufficient permissions)
- **404 Not Found**: Resource not found
- **422 Unprocessable Entity**: Validation errors
- **500 Internal Server Error**: Server error

### Authentication Errors

**401 Unauthorized**:
```json
{
  "success": false,
  "message": "Unauthenticated"
}
```

**403 Forbidden**:
```json
{
  "success": false,
  "message": "Unauthorized to access this resource"
}
```

### Validation Errors

**422 Unprocessable Entity**:
```json
{
  "success": false,
  "message": "The given data was invalid.",
  "errors": {
    "rating": ["The rating field is required."],
    "comment": ["The comment field must not be greater than 1000 characters."]
  }
}
```

## 🎯 Frontend Integration Tips

### 1. Map Integration (Flutter/React)

```javascript
// Fetch properties for map clustering
const fetchPropertiesForMap = async (bounds) => {
  const response = await fetch('/api/v1/bnbs/search/map');
  const data = await response.json();
  
  // Use data.data.properties for map markers
  data.data.properties.forEach(property => {
    // Add marker at property.latitude, property.longitude
    addMapMarker(property);
  });
};

// Search within radius
const searchNearby = async (lat, lng, radius = 5) => {
  const response = await fetch(
    `/api/v1/bnbs/search/nearby?latitude=${lat}&longitude=${lng}&radius=${radius}`
  );
  return response.json();
};
```

### 2. Advanced Search Implementation

```javascript
const buildSearchUrl = (filters) => {
  const params = new URLSearchParams();
  
  if (filters.minPrice) params.append('min_price', filters.minPrice);
  if (filters.maxPrice) params.append('max_price', filters.maxPrice);
  if (filters.amenities) {
    filters.amenities.forEach(amenity => {
      params.append('amenities[]', amenity);
    });
  }
  if (filters.checkIn) params.append('check_in', filters.checkIn);
  if (filters.checkOut) params.append('check_out', filters.checkOut);
  
  return `/api/v1/bnbs?${params.toString()}`;
};
```

### 3. Review System Integration

```javascript
const submitReview = async (bnbId, reviewData, token) => {
  try {
    const response = await fetch(`/api/v1/bnbs/${bnbId}/reviews`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${token}`,
        'Accept': 'application/json'
      },
      body: JSON.stringify(reviewData)
    });
    
    const result = await response.json();
    
    if (!response.ok) {
      if (response.status === 422 && result.message.includes('already reviewed')) {
        throw new Error('You have already reviewed this property');
      }
      throw new Error(result.message);
    }
    
    return result.data;
  } catch (error) {
    console.error('Review submission failed:', error);
    throw error;
  }
};
```

### 4. Support Ticket Integration

```javascript
const createSupportTicket = async (ticketData, token) => {
  const response = await fetch('/api/v1/support/tickets', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
      'Accept': 'application/json'
    },
    body: JSON.stringify(ticketData)
  });
  
  const result = await response.json();
  
  if (!response.ok) {
    throw new Error(result.message);
  }
  
  return result.data;
};

// Usage
const ticket = await createSupportTicket({
  subject: "Payment Issue",
  message: "I'm having trouble with payment",
  priority: "high",
  category: "billing"
}, userToken);
```

### 5. Availability Checking

```javascript
const checkAvailability = async (bnbId, checkIn, checkOut) => {
  const response = await fetch(`/api/v1/bnbs/${bnbId}/availability/check`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json'
    },
    body: JSON.stringify({
      check_in: checkIn,
      check_out: checkOut
    })
  });
  
  const result = await response.json();
  
  if (!response.ok) {
    throw new Error(result.message);
  }
  
  return result.data;
};
```

## 🔄 Real-time Features

### Notification Polling

```javascript
const pollNotifications = async (token) => {
  try {
    const response = await fetch('/api/v1/notifications', {
      headers: {
        'Authorization': `Bearer ${token}`,
        'Accept': 'application/json'
      }
    });
    
    const result = await response.json();
    
    if (response.ok) {
      const unreadCount = result.data.data.filter(n => !n.is_read).length;
      updateNotificationBadge(unreadCount);
    }
  } catch (error) {
    console.error('Failed to fetch notifications:', error);
  }
};

// Poll every 30 seconds
setInterval(() => pollNotifications(userToken), 30000);
```

## 📱 Mobile-Specific Considerations

### 1. Image Handling
- All image URLs are from Cloudinary CDN
- Support for responsive image transformations
- Automatic format optimization (WebP, etc.)

### 2. Offline Support
- Cache property listings for offline viewing
- Store search results locally
- Sync support tickets when connection restored

### 3. Performance Tips
- Use pagination for large lists
- Implement infinite scrolling for property listings
- Cache map data for better performance
- Debounce search inputs to reduce API calls

## 🎉 Summary

This integration guide covers all the advanced features added to the BNB Management System:

- **Advanced Search & Filtering**: Multi-parameter property search
- **Geolocation Features**: Map integration and proximity search
- **Review System**: Complete rating and review functionality
- **Support Tickets**: Professional customer support system
- **Availability Calendar**: Smart booking and pricing management
- **Notifications**: Real-time notification system
- **Analytics**: Business insights and metrics

All endpoints are production-ready with comprehensive error handling, validation, and authentication. The API is optimized for mobile applications and provides consistent, well-structured responses perfect for frontend integration.