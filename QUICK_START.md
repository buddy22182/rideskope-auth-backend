# Quick Start - Express.js Auth Backend

## Step 1: Install Dependencies

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
npm install
```

## Step 2: Create .env File

```bash
cp .env.example .env
```

Edit `.env` and update database credentials:
```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=rideskope
DB_USER=postgres
DB_PASSWORD=your_password_here
```

## Step 3: Make Sure Database Exists

The backend uses the same PostgreSQL database from the `backend` directory. Make sure:
1. PostgreSQL is running
2. Database `rideskope` exists
3. Migrations are applied (from `backend/migrations/`)

## Step 4: Start the Server

```bash
npm run dev
```

You should see:
```
✅ Rideskope Auth Backend running on http://0.0.0.0:4000
   Health check: http://localhost:4000/health
   Sign up: POST http://localhost:4000/auth/signup
   Sign in: POST http://localhost:4000/auth/signin
```

## Step 5: Test the Server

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

## Step 6: Update iOS App

The iOS app (`AuthService.swift`) is already updated to use:
- `http://localhost:4000` for simulator
- `http://10.156.73.160:4000` for physical device (update IP if needed)

## For Physical Device Testing

1. Find your Mac's IP address:
   ```bash
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```

2. Update `AuthService.swift` with your Mac's IP:
   ```swift
   return "http://YOUR_MAC_IP:4000"
   ```

3. Make sure your iPhone and Mac are on the same Wi-Fi network

## Using ngrok (Optional)

For testing from anywhere:

1. Install ngrok: https://ngrok.com/download
2. Start ngrok:
   ```bash
   ngrok http 4000
   ```
3. Update `AuthService.swift`:
   ```swift
   return "https://your-ngrok-url.ngrok.io"
   ```

## Troubleshooting

**Database connection error:**
- Check PostgreSQL is running: `pg_isready`
- Verify database exists: `psql -l | grep rideskope`
- Check `.env` file has correct credentials

**Port already in use:**
- Change port in `.env`: `PORT=4001`
- Or stop other services on port 4000

**iOS app can't connect:**
- Simulator: Use `http://localhost:4000`
- Physical device: Use `http://YOUR_MAC_IP:4000` (same Wi-Fi)
- Check firewall settings on Mac

## API Endpoints

- `POST /auth/signup` - Create account
- `POST /auth/signin` - Sign in
- `POST /auth/refresh` - Refresh token
- `POST /auth/signout` - Sign out
- `GET /auth/profile` - Get profile (requires auth header)
- `GET /health` - Health check

## Advantages

✅ **Simple and reliable** - No complex service discovery  
✅ **Fast startup** - No compilation issues  
✅ **Easy to debug** - Standard Express.js  
✅ **Same API** - Drop-in replacement for Encore  
✅ **Works immediately** - No configuration headaches

