# Express.js Auth Backend Setup

## Quick Start

1. **Install dependencies:**
   ```bash
   cd /Users/sebastien/Desktop/Rideskope/auth-backend
   npm install
   ```

2. **Create `.env` file:**
   ```bash
   cp .env.example .env
   ```

3. **Configure database in `.env`:**
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=rideskope
   DB_USER=postgres
   DB_PASSWORD=your_password
   ```

4. **Make sure database exists and migrations are applied:**
   ```bash
   # From the backend directory (where migrations are)
   cd ../backend
   # Run your existing migrations
   ```

5. **Start the server:**
   ```bash
   cd /Users/sebastien/Desktop/Rideskope/auth-backend
   npm run dev
   ```

6. **Test the server:**
   ```bash
   # Health check
   curl http://localhost:4000/health

   # Sign up
   curl -X POST http://localhost:4000/auth/signup \
     -H "Content-Type: application/json" \
     -d '{"email":"test@test.com","password":"test12345","name":"Test User"}'

   # Sign in
   curl -X POST http://localhost:4000/auth/signin \
     -H "Content-Type: application/json" \
     -d '{"email":"test@test.com","password":"test12345"}'
   ```

## For Physical iOS Device

If testing on a physical iPhone, update `AuthService.swift` with your Mac's IP address:

```swift
private var baseURL: String {
    #if targetEnvironment(simulator)
    return "http://localhost:4000"
    #else
    return "http://YOUR_MAC_IP:4000"  // Replace with your Mac's IP
    #endif
}
```

To find your Mac's IP:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

## Using ngrok (for testing from anywhere)

1. Install ngrok: https://ngrok.com/download
2. Start ngrok:
   ```bash
   ngrok http 4000
   ```
3. Update `AuthService.swift` with the ngrok URL:
   ```swift
   return "https://your-ngrok-url.ngrok.io"
   ```

## API Endpoints

- `POST /auth/signup` - Create account
- `POST /auth/signin` - Sign in
- `POST /auth/refresh` - Refresh token
- `POST /auth/signout` - Sign out
- `GET /auth/profile` - Get profile (requires auth)
- `GET /health` - Health check

## Database

Uses the same PostgreSQL database and schema from the `backend` directory. Make sure migrations are applied.

## Advantages Over Encore

- ✅ **Simple and reliable** - No complex service discovery
- ✅ **Easy to debug** - Standard Express.js
- ✅ **Fast startup** - No compilation issues
- ✅ **Works immediately** - No configuration headaches
- ✅ **Same API** - Drop-in replacement for Encore endpoints

