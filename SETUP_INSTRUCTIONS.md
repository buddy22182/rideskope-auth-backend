# Setup Instructions - Express.js Auth Backend

## Step 1: Install Dependencies

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
npm install
```

## Step 2: Create .env File

The `.env.example` file now exists. Copy it to create your `.env` file:

```bash
cp .env.example .env
```

Or create it manually:

```bash
cat > .env << 'EOF'
# Server Configuration
PORT=4000
NODE_ENV=development

# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=rideskope
DB_USER=postgres
DB_PASSWORD=postgres

# JWT Configuration
JWT_SECRET=dev-jwt-secret-key-minimum-32-characters-long-for-security
JWT_REFRESH_SECRET=dev-refresh-secret-key-minimum-32-characters-long-for-security
JWT_ACCESS_TOKEN_EXPIRY=15m
JWT_REFRESH_TOKEN_EXPIRY=7d
EOF
```

## Step 3: Update Database Credentials

Edit the `.env` file and update the database credentials:

```bash
# Open .env in your editor
nano .env
# or
open -e .env
```

Update these lines with your actual PostgreSQL credentials:
- `DB_HOST=localhost` (usually localhost)
- `DB_PORT=5432` (default PostgreSQL port)
- `DB_NAME=rideskope` (your database name)
- `DB_USER=postgres` (your PostgreSQL username)
- `DB_PASSWORD=postgres` (your PostgreSQL password)

## Step 4: Verify Database Connection

Make sure PostgreSQL is running and the database exists:

```bash
# Check if PostgreSQL is running
pg_isready

# Check if database exists
psql -U postgres -l | grep rideskope

# If database doesn't exist, create it:
psql -U postgres -c "CREATE DATABASE rideskope;"
```

## Step 5: Run Migrations

Make sure your database migrations are applied from the `backend` directory:

```bash
# From the backend directory
cd /Users/sebastien/Desktop/Rideskope/backend

# Apply migrations (you'll need to do this manually or use your migration tool)
# The migrations should create:
# - users table
# - refresh_tokens table
# - indexes
```

## Step 6: Start the Server

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
npm run dev
```

You should see:
```
✅ Connected to PostgreSQL database
✅ Rideskope Auth Backend running on http://0.0.0.0:4000
   Health check: http://localhost:4000/health
   Sign up: POST http://localhost:4000/auth/signup
   Sign in: POST http://localhost:4000/auth/signin
```

## Step 7: Test the Server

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

## Troubleshooting

**Database connection error:**
- Check PostgreSQL is running: `pg_isready`
- Verify credentials in `.env` file
- Check database exists: `psql -U postgres -l | grep rideskope`

**Port already in use:**
- Change port in `.env`: `PORT=4001`
- Or stop other services on port 4000

**"Cannot find module" errors:**
- Run `npm install` again
- Make sure you're in the `auth-backend` directory

**Migration errors:**
- Make sure migrations from `backend/migrations/` are applied
- Check that `users` and `refresh_tokens` tables exist

## For iOS App

The iOS app is already configured to use:
- **Simulator**: `http://localhost:4000`
- **Physical Device**: `http://10.156.73.160:4000` (update IP if needed)

To find your Mac's IP:
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1
```

