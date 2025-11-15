# Start Here - PostgreSQL Setup

## Quick Solution (Recommended)

Run the automated setup script:

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
./SIMPLE_SETUP.sh
```

This will:
- ✅ Install PostgreSQL (if needed)
- ✅ Start PostgreSQL
- ✅ Create the database
- ✅ Create all tables
- ✅ Update .env file

## Manual Setup (If Script Doesn't Work)

### Step 1: Install PostgreSQL

```bash
# Install PostgreSQL using Homebrew
brew install postgresql@15

# Start PostgreSQL
brew services start postgresql@15

# Add to PATH (if needed)
echo 'export PATH="/opt/homebrew/opt/postgresql@15/bin:$PATH"' >> ~/.zprofile
echo 'export PATH="/usr/local/opt/postgresql@15/bin:$PATH"' >> ~/.zprofile
source ~/.zprofile
```

### Step 2: Verify PostgreSQL is Running

```bash
# Check if PostgreSQL is running
pg_isready

# You should see: /tmp/.s.PGSQL.5432: accepting connections
```

### Step 3: Find Your Username

On macOS, your PostgreSQL username is your system username:

```bash
whoami
# This will show: sebastien (or your username)
```

### Step 4: Create Database and Tables

Run the database setup script:

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
./setup-db.sh
```

Or manually:

```bash
# Create database
createdb rideskope

# Connect to database
psql -d rideskope
```

Then paste this SQL:

```sql
-- Users table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT NOT NULL UNIQUE,
    name TEXT,
    password_hash TEXT NOT NULL,
    profile_image_url TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW(),
    last_login TIMESTAMP,
    email_verified BOOLEAN NOT NULL DEFAULT false,
    account_status TEXT NOT NULL DEFAULT 'active',
    failed_login_attempts INTEGER NOT NULL DEFAULT 0,
    locked_until TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_users_email_lower ON users(LOWER(email));
CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_users_account_status ON users(account_status) WHERE account_status = 'active';

-- Refresh tokens table
CREATE TABLE IF NOT EXISTS refresh_tokens (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    last_used_at TIMESTAMP,
    device_info TEXT,
    ip_address TEXT
);

CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_token_hash ON refresh_tokens(token_hash);

-- Exit
\q
```

### Step 5: Update .env File

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
nano .env
```

Update these lines (replace `sebastien` with your username):
```env
DB_USER=sebastien  # Your system username (from 'whoami' command)
DB_PASSWORD=       # Leave empty for local connections
DB_NAME=rideskope
DB_HOST=localhost
DB_PORT=5432
```

### Step 6: Test the Server

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
npm run dev
```

You should see:
```
✅ Connected to PostgreSQL database
✅ Rideskope Auth Backend running on http://0.0.0.0:4000
```

### Step 7: Test the API

In a new terminal:

```bash
# Health check
curl http://localhost:4000/health

# Sign up
curl -X POST http://localhost:4000/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"test12345","name":"Test User"}'
```

## Troubleshooting

### "psql: command not found"
- PostgreSQL is not installed
- Run: `brew install postgresql@15`
- Add to PATH (see Step 1)

### "role postgres does not exist"
- Use your system username, not `postgres`
- Update `.env`: `DB_USER=sebastien` (your username)

### "database rideskope does not exist"
- Create it: `createdb rideskope`
- Or run: `./setup-db.sh`

### "password authentication failed"
- Leave password empty in `.env`: `DB_PASSWORD=`
- Local connections don't need passwords on macOS

### "could not connect to server"
- Start PostgreSQL: `brew services start postgresql@15`
- Check if running: `pg_isready`

## Quick Commands

```bash
# Install PostgreSQL
brew install postgresql@15
brew services start postgresql@15

# Create database
createdb rideskope

# Run setup script
cd /Users/sebastien/Desktop/Rideskope/auth-backend
./setup-db.sh

# Start server
npm run dev
```

## Next Steps

1. ✅ Install PostgreSQL
2. ✅ Create database
3. ✅ Update .env file
4. ✅ Start server: `npm run dev`
5. ✅ Test API: `curl http://localhost:4000/health`

## Documentation

- `INSTALL_POSTGRESQL.md` - Complete installation guide
- `POSTGRESQL_SETUP.md` - Database setup details
- `QUICK_SETUP.md` - Quick reference
- `README_SETUP.md` - Setup summary

