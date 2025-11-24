# krish_chan Backend

Backend API for krish_chan Flutter Application built with Node.js, Express.js, and MongoDB.

## Folder Structure

```
krish_chan_backend/
├── src/
│   ├── config/           # Configuration files (database connection)
│   │   └── database.js   # MongoDB connection setup
│   ├── controllers/      # Business logic for routes
│   │   └── authController.js
│   ├── models/           # Mongoose schemas
│   │   └── User.js
│   ├── routes/           # API route definitions
│   │   └── authRoutes.js
│   ├── middleware/       # Custom middleware
│   │   └── auth.js       # JWT authentication middleware
│   ├── utils/            # Utility functions
│   │   └── tokenUtils.js # JWT token generation
│   └── index.js          # Main server file
├── .env                  # Environment variables (don't commit!)
├── .gitignore           # Git ignore file
├── package.json         # Dependencies
└── README.md            # This file
```

## Installation

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Create .env file** (Already created with default values)
   
3. **Start the server:**
   ```bash
   # Production
   npm start
   
   # Development (with auto-reload)
   npm run dev
   ```

## Environment Variables

Create a `.env` file in the root with:

```
MONGODB_URI=mongodb+srv://root:root%40123@krish-chan.sxpmstw.mongodb.net/krish-chan?retryWrites=true&w=majority
JWT_SECRET=your_jwt_secret_key
JWT_EXPIRE=7d
PORT=3000
NODE_ENV=development
FRONTEND_URL=http://localhost:3001
```

## API Endpoints

### Authentication Routes (`/api/auth`)

#### 1. Register User
- **Endpoint:** `POST /api/auth/register`
- **Body:**
  ```json
  {
    "firstName": "John",
    "lastName": "Doe",
    "email": "john@example.com",
    "phone": "+1234567890",
    "password": "password123",
    "dateOfBirth": "1990-01-15"
  }
  ```
- **Response:**
  ```json
  {
    "success": true,
    "message": "User registered successfully",
    "token": "jwt_token_here",
    "user": {
      "id": "user_id",
      "firstName": "John",
      "lastName": "Doe",
      "email": "john@example.com"
    }
  }
  ```

#### 2. Login User
- **Endpoint:** `POST /api/auth/login`
- **Body:**
  ```json
  {
    "email": "john@example.com",
    "password": "password123",
    "rememberMe": true
  }
  ```
- **Response:** Returns token and user info

#### 3. Google Login
- **Endpoint:** `POST /api/auth/google-login`
- **Body:**
  ```json
  {
    "idToken": "google_id_token",
    "firstName": "John",
    "lastName": "Doe",
    "email": "john@example.com",
    "profileImage": "image_url"
  }
  ```
- **Response:** Returns token and user info

#### 4. Get Current User
- **Endpoint:** `GET /api/auth/me`
- **Headers:** `Authorization: Bearer jwt_token`
- **Response:** Current user info

#### 5. Logout
- **Endpoint:** `POST /api/auth/logout`
- **Headers:** `Authorization: Bearer jwt_token`

## Database Schema

### User Model

```javascript
{
  _id: ObjectId,
  firstName: String (required),
  lastName: String (required),
  email: String (required, unique),
  phone: String,
  password: String (hashed, required for email/password auth),
  dateOfBirth: Date,
  googleId: String (unique, for Google OAuth),
  profileImage: String,
  rememberMe: Boolean,
  createdAt: Date,
  updatedAt: Date
}
```

## Features

✅ User Registration with Email & Password
✅ User Login with Email & Password
✅ Google OAuth Integration
✅ JWT Token-based Authentication
✅ Password Hashing with bcryptjs
✅ CORS Configuration for Flutter App
✅ MongoDB Atlas Connection
✅ Protected Routes
✅ Email Validation
✅ Error Handling

## Getting Started with Flutter Integration

### 1. Install HTTP package in Flutter
```bash
flutter pub add http
```

### 2. Update your Flutter app's package name in the package used for HTTP requests
```dart
import 'package:http/http.dart' as http;
```

### 3. Create an API service class in your Flutter app
```dart
class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';
  
  static Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
      }),
    );
    
    return jsonDecode(response.body);
  }
}
```

## Testing Endpoints

You can test the API using:
- **Postman** - Import the endpoints
- **Thunder Client** - VS Code extension
- **cURL** - Command line

Example cURL:
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "firstName":"John",
    "lastName":"Doe",
    "email":"john@example.com",
    "password":"password123"
  }'
```

## Dependencies

- **express** - Web framework
- **mongoose** - MongoDB ODM
- **bcryptjs** - Password hashing
- **jsonwebtoken** - JWT tokens
- **cors** - Cross-origin requests
- **dotenv** - Environment variables
- **validator** - Data validation
- **nodemon** - Auto-reload during development

## Common Issues & Solutions

### MongoDB Connection Error
- Verify MongoDB URI in .env
- Check network access in MongoDB Atlas (IP whitelist)
- Ensure database name is correct

### CORS Issues
- Add Flutter app's IP to CORS origins in index.js
- For emulator: use `10.0.2.2:3000` instead of `localhost:3000`

### Token Issues
- Ensure JWT_SECRET is set in .env
- Token expires after JWT_EXPIRE duration
- Send token in Authorization header: `Bearer token_here`

## Production Checklist

- [ ] Change JWT_SECRET to a strong value
- [ ] Update NODE_ENV to "production"
- [ ] Configure proper CORS origins
- [ ] Set up HTTPS
- [ ] Add rate limiting
- [ ] Add input sanitization
- [ ] Add request logging
- [ ] Deploy to a hosting service (Heroku, Railway, DigitalOcean, etc.)

## License

ISC
