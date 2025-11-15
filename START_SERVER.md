# Start Express.js Auth Backend

## Quick Start

1. **Navigate to auth-backend directory:**
   ```bash
   cd /Users/sebastien/Desktop/Rideskope/auth-backend
   ```

2. **Create .env file (if not exists):**
   ```bash
   cp .env.example .env
   ```

3. **Edit .env file with your database credentials:**
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=rideskope
   DB_USER=postgres
   DB_PASSWORD=your_password_here
   ```

4. **Make sure PostgreSQL is running and database exists:**
   ```bash
   # Check PostgreSQL is running
   pg_isready
   
   # Check database exists
   psql -l | grep rideskope
   ```

5. **Start the server:**
   ```bash
   npm run dev
   ```

## Expected Output

```
✅ Connected to PostgreSQL database
✅ Rideskope Auth Backend running on http://0.0.0.0:4000
   Health check: http://localhost:4000/health
   Sign up: POST http://localhost:4000/auth/signup
   Sign in: POST http://localhost:4000/auth/signin
```

## Test the Server

In a new terminal:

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

## For iOS App

The iOS app is already configured to use:
- **Simulator**: `http://localhost:4000`
- **Physical Device**: `http://10.156.73.160:4000` (update IP if needed)

To find your Mac's IP:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

## Troubleshooting

**Database connection error:**
- Check PostgreSQL is running: `pg_isready`
- Verify credentials in `.env` file
- Check database exists: `psql -l | grep rideskope`

**Port already in use:**
- Change port in `.env`: `PORT=4001`
- Or stop other services on port 4000

**Migrations not applied:**
- Run migrations from `backend/migrations/` directory
- Make sure `refresh_tokens` table exists

## API Endpoints

- `POST /auth/signup` - Create account
- `POST /auth/signin` - Sign in  
- `POST /auth/refresh` - Refresh token
- `POST /auth/signout` - Sign out
- `GET /auth/profile` - Get profile (requires Authorization header)
- `GET /health` - Health check

## Advantages Over Encore

✅ **Simple and reliable** - No service discovery issues  
✅ **Fast startup** - No compilation delays  
✅ **Easy to debug** - Standard Express.js logging  
✅ **Same API** - Drop-in replacement  
✅ **Works immediately** - No configuration headaches

