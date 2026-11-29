const swaggerSpec = {
  openapi: '3.0.0',
  info: {
    title: 'VoltNetwork EV Charging API',
    version: '1.0.0',
    description: 'Node.js Express MVC + MySQL (ujjwal) REST API for VoltNetwork EV Charging Flutter App',
  },
  servers: [
    {
      url: 'http://localhost:3000',
      description: 'Local Development Server',
    },
  ],
  components: {
    securitySchemes: {
      bearerAuth: {
        type: 'http',
        scheme: 'bearer',
        bearerFormat: 'JWT',
      },
    },
  },
  security: [{ bearerAuth: [] }],
  tags: [
    { name: 'Health', description: 'Server & database health check' },
    { name: 'Auth & Users', description: 'Authentication and user profile management' },
    { name: 'Dashboard', description: 'Driver and Station Owner dashboard metrics' },
    { name: 'Stations', description: 'EV charging stations & favorites' },
    { name: 'Chargers', description: 'Charger bays & status management' },
    { name: 'Bookings', description: 'Slot reservations & payments' },
    { name: 'Reviews', description: 'Station reviews & owner replies' },
    { name: 'Notifications', description: 'User notifications' },
  ],
  paths: {
    '/api/health': {
      get: {
        tags: ['Health'],
        summary: 'Check API and MySQL database connection',
        responses: {
          200: { description: 'Connected to MySQL (ujjwal)' },
        },
      },
    },
    '/api/auth/login': {
      post: {
        tags: ['Auth & Users'],
        summary: 'Login as driver or station owner',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'password'],
                properties: {
                  email: { type: 'string', example: 'ujwal@mku.ac.in' },
                  password: { type: 'string', example: 'password123' },
                  role: { type: 'string', enum: ['driver', 'owner'], example: 'driver' },
                },
              },
            },
          },
        },
        responses: {
          200: { description: 'Login successful' },
          401: { description: 'Invalid credentials' },
        },
      },
    },
    '/api/auth/register': {
      post: {
        tags: ['Auth & Users'],
        summary: 'Register a new driver or station owner',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['name', 'email', 'password'],
                properties: {
                  name: { type: 'string', example: 'New Driver' },
                  email: { type: 'string', example: 'newdriver@example.com' },
                  password: { type: 'string', example: 'password123' },
                  role: { type: 'string', enum: ['driver', 'owner'], example: 'driver' },
                  company_name: { type: 'string', example: 'VoltHub Networks' },
                  phone: { type: 'string', example: '+91 98765 43210' },
                  vehicle_name: { type: 'string', example: 'Tesla Model 3' },
                },
              },
            },
          },
        },
        responses: {
          201: { description: 'Account created successfully' },
        },
      },
    },
    '/api/auth/me': {
      get: {
        tags: ['Auth & Users'],
        summary: 'Get currently authenticated user from JWT',
        security: [{ bearerAuth: [] }],
        responses: {
          200: { description: 'Authenticated user profile' },
          401: { description: 'Missing or invalid JWT token' },
        },
      },
    },
    '/api/auth/verify-token': {
      get: {
        tags: ['Auth & Users'],
        summary: 'Verify JWT token validity and decode claims',
        security: [{ bearerAuth: [] }],
        responses: {
          200: { description: 'Token is valid' },
          401: { description: 'Token is invalid or expired' },
        },
      },
    },
    '/api/auth/token': {
      post: {
        tags: ['Auth & Users'],
        summary: 'Generate or refresh JWT token',
        requestBody: {
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  email: { type: 'string', example: 'ujwal@mku.ac.in' },
                  user_id: { type: 'integer', example: 1 },
                },
              },
            },
          },
        },
        responses: {
          200: { description: 'Fresh JWT token issued' },
        },
      },
    },
    '/api/auth/forgot-password': {
      post: {
        tags: ['Auth & Users'],
        summary: 'Send 4-digit OTP for password reset',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email'],
                properties: { email: { type: 'string', example: 'ujwal@mku.ac.in' } },
              },
            },
          },
        },
        responses: { 200: { description: 'OTP sent' }, 404: { description: 'User not found' } },
      },
    },
    '/api/auth/verify-otp': {
      post: {
        tags: ['Auth & Users'],
        summary: 'Verify 4-digit password reset OTP',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'otp'],
                properties: {
                  email: { type: 'string', example: 'ujwal@mku.ac.in' },
                  otp: { type: 'string', example: '1234' },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'OTP verified' }, 400: { description: 'Invalid or expired OTP' } },
      },
    },
    '/api/auth/reset-password': {
      post: {
        tags: ['Auth & Users'],
        summary: 'Reset user password by email',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['email', 'new_password'],
                properties: {
                  email: { type: 'string', example: 'ujwal@mku.ac.in' },
                  new_password: { type: 'string', example: 'password123' },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'Password updated' } },
      },
    },
    '/api/users/{id}': {
      get: {
        tags: ['Auth & Users'],
        summary: 'Get user profile by ID',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'integer', example: 1 } }],
        responses: { 200: { description: 'User profile' } },
      },
      put: {
        tags: ['Auth & Users'],
        summary: 'Update user profile',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'integer', example: 1 } }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  name: { type: 'string', example: 'Ujjwal Ramani' },
                  phone: { type: 'string', example: '+91 98765 43210' },
                  vehicle_name: { type: 'string', example: 'Tesla Model 3 Long Range' },
                  vehicle_plate: { type: 'string', example: 'GJ-03-EV-8492' },
                  company_name: { type: 'string', example: 'VoltHub Networks' },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'Profile updated' } },
      },
    },
    '/api/dashboard': {
      get: {
        tags: ['Dashboard'],
        summary: 'Get driver or owner dashboard summary',
        parameters: [
          { name: 'role', in: 'query', required: true, schema: { type: 'string', enum: ['driver', 'owner'], example: 'driver' } },
          { name: 'user_id', in: 'query', required: true, schema: { type: 'integer', example: 1 } },
        ],
        responses: { 200: { description: 'Dashboard metrics and summary' } },
      },
    },
    '/api/stations': {
      get: {
        tags: ['Stations'],
        summary: 'List all charging stations',
        parameters: [
          { name: 'owner_id', in: 'query', schema: { type: 'integer' } },
          { name: 'user_id', in: 'query', schema: { type: 'integer' } },
          { name: 'category', in: 'query', schema: { type: 'string' } },
          { name: 'search', in: 'query', schema: { type: 'string' } },
        ],
        responses: { 200: { description: 'List of stations' } },
      },
      post: {
        tags: ['Stations'],
        summary: 'Create a new charging station',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['owner_id', 'name', 'address'],
                properties: {
                  owner_id: { type: 'integer', example: 3 },
                  name: { type: 'string', example: 'VoltPark Express' },
                  address: { type: 'string', example: '400 Mission St, San Francisco' },
                  price_per_kwh: { type: 'number', example: 19.5 },
                },
              },
            },
          },
        },
        responses: { 201: { description: 'Station created' } },
      },
    },
    '/api/stations/{id}': {
      get: {
        tags: ['Stations'],
        summary: 'Get station details, chargers, and reviews',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'integer', example: 1 } }],
        responses: { 200: { description: 'Station details' } },
      },
      put: {
        tags: ['Stations'],
        summary: 'Update a station',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'integer', example: 1 } }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  name: { type: 'string' },
                  address: { type: 'string' },
                  price_per_kwh: { type: 'number' },
                  is_online: { type: 'boolean' },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'Station updated' } },
      },
    },
    '/api/stations/favorite': {
      post: {
        tags: ['Stations'],
        summary: 'Toggle favorite status for a station',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['user_id', 'station_id'],
                properties: {
                  user_id: { type: 'integer', example: 1 },
                  station_id: { type: 'integer', example: 1 },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'Favorite toggled' } },
      },
    },
    '/api/chargers': {
      get: {
        tags: ['Chargers'],
        summary: 'List chargers by station or owner',
        parameters: [
          { name: 'station_id', in: 'query', schema: { type: 'integer' } },
          { name: 'owner_id', in: 'query', schema: { type: 'integer' } },
        ],
        responses: { 200: { description: 'List of chargers' } },
      },
      post: {
        tags: ['Chargers'],
        summary: 'Add a new charger bay',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['station_id', 'name'],
                properties: {
                  station_id: { type: 'integer', example: 1 },
                  name: { type: 'string', example: 'DC Fast Charger #04' },
                  connector_type: { type: 'string', example: 'CCS2' },
                  power_kw: { type: 'integer', example: 150 },
                  price_per_kwh: { type: 'number', example: 20 },
                },
              },
            },
          },
        },
        responses: { 201: { description: 'Charger added' } },
      },
    },
    '/api/chargers/{id}/status': {
      patch: {
        tags: ['Chargers'],
        summary: 'Enable or disable a charger',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'integer', example: 1 } }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  is_enabled: { type: 'boolean', example: true },
                  status: { type: 'string', example: 'Available' },
                  disable_reason: { type: 'string', example: '' },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'Charger status updated' } },
      },
    },
    '/api/bookings': {
      get: {
        tags: ['Bookings'],
        summary: 'List bookings for a driver or owner',
        parameters: [
          { name: 'user_id', in: 'query', schema: { type: 'integer' } },
          { name: 'owner_id', in: 'query', schema: { type: 'integer' } },
          { name: 'status', in: 'query', schema: { type: 'string' } },
        ],
        responses: { 200: { description: 'List of bookings' } },
      },
      post: {
        tags: ['Bookings'],
        summary: 'Create a booking and payment record',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['user_id', 'station_id'],
                properties: {
                  user_id: { type: 'integer', example: 1 },
                  station_id: { type: 'integer', example: 1 },
                  vehicle_info: { type: 'string', example: 'Tesla Model 3 Long Range' },
                  booking_date: { type: 'string', example: '2026-11-26' },
                  time_slot: { type: 'string', example: '08:30 AM' },
                  duration_minutes: { type: 'integer', example: 45 },
                  estimated_cost: { type: 'number', example: 360 },
                  payment_method: { type: 'string', example: 'UPI' },
                },
              },
            },
          },
        },
        responses: { 201: { description: 'Booking confirmed' } },
      },
    },
    '/api/bookings/{id}/status': {
      patch: {
        tags: ['Bookings'],
        summary: 'Update booking status',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'integer', example: 1 } }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['status'],
                properties: {
                  status: { type: 'string', enum: ['Upcoming', 'Active', 'Charging Now', 'Completed', 'Cancelled'] },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'Booking status updated' } },
      },
    },
    '/api/reviews': {
      get: {
        tags: ['Reviews'],
        summary: 'List reviews by station or owner',
        parameters: [
          { name: 'station_id', in: 'query', schema: { type: 'integer' } },
          { name: 'owner_id', in: 'query', schema: { type: 'integer' } },
        ],
        responses: { 200: { description: 'List of reviews' } },
      },
      post: {
        tags: ['Reviews'],
        summary: 'Submit a station review',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['station_id', 'user_id', 'rating', 'comment'],
                properties: {
                  station_id: { type: 'integer', example: 1 },
                  user_id: { type: 'integer', example: 1 },
                  rating: { type: 'integer', example: 5 },
                  comment: { type: 'string', example: 'Great fast charger!' },
                },
              },
            },
          },
        },
        responses: { 201: { description: 'Review submitted' } },
      },
    },
    '/api/reviews/{id}/reply': {
      post: {
        tags: ['Reviews'],
        summary: 'Owner reply to a review',
        parameters: [{ name: 'id', in: 'path', required: true, schema: { type: 'integer', example: 1 } }],
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                required: ['owner_reply'],
                properties: { owner_reply: { type: 'string', example: 'Thank you for charging with us!' } },
              },
            },
          },
        },
        responses: { 200: { description: 'Reply posted' } },
      },
    },
    '/api/notifications': {
      get: {
        tags: ['Notifications'],
        summary: 'List notifications for a user',
        parameters: [{ name: 'user_id', in: 'query', required: true, schema: { type: 'integer', example: 1 } }],
        responses: { 200: { description: 'List of notifications' } },
      },
    },
    '/api/notifications/mark-read': {
      post: {
        tags: ['Notifications'],
        summary: 'Mark notification(s) as read',
        requestBody: {
          required: true,
          content: {
            'application/json': {
              schema: {
                type: 'object',
                properties: {
                  user_id: { type: 'integer', example: 1 },
                  notification_id: { type: 'integer' },
                },
              },
            },
          },
        },
        responses: { 200: { description: 'Marked as read' } },
      },
    },
  },
};

module.exports = swaggerSpec;
