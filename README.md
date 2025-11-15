# Rideskope Authentication Backend

Simple Express.js backend for user authentication with JWT tokens.

## Setup

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Create `.env` file:**
   ```bash
   cp .env.example .env
   ```

3. **Configure database:**
   - Update `.env` with your PostgreSQL credentials
   - Make sure the database exists and migrations are applied

4. **Run migrations:**
   ```bash
   # Run migrations from the backend directory
   cd ../backend
   # Use your existing migrations
   ```

5. **Start the server:**
   ```bash
   # Development mode
   npm run dev

   # Production mode
   npm run build
   npm start
   ```

## API Endpoints

- `POST /auth/signup` - Create a new account
- `POST /auth/signin` - Sign in
- `POST /auth/refresh` - Refresh access token
- `POST /auth/signout` - Sign out
- `GET /auth/profile` - Get user profile (requires authentication)
- `GET /health` - Health check

## Environment Variables

- `PORT` - Server port (default: 4000)
- `DB_HOST` - Database host
- `DB_PORT` - Database port
- `DB_NAME` - Database name
- `DB_USER` - Database user
- `DB_PASSWORD` - Database password
- `JWT_SECRET` - JWT secret for access tokens
- `JWT_REFRESH_SECRET` - JWT secret for refresh tokens

## Testing

```bash
# Test signup
curl -X POST http://localhost:4000/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test12345"}'

# Test signin
curl -X POST http://localhost:4000/auth/signin \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test12345"}'
```

