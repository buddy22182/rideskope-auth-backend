# PostgreSQL Setup Guide for macOS

## Step 1: Check if PostgreSQL is Installed

```bash
which psql
psql --version
```

If these commands don't work, PostgreSQL is not installed.

## Step 2: Install PostgreSQL (if not installed)

### Option A: Using Homebrew (Recommended)

```bash
# Install Homebrew if you don't have it
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install PostgreSQL
brew install postgresql@15

# Start PostgreSQL service
brew services start postgresql@15
```

### Option B: Using PostgreSQL.app (GUI)

1. Download from: https://postgresapp.com/
2. Install and launch the app
3. Click "Initialize" to create a new server
4. Add PostgreSQL to your PATH:
   ```bash
   sudo mkdir -p /etc/paths.d &&
   echo /Applications/Postgres.app/Contents/Versions/latest/bin | sudo tee /etc/paths.d/postgresapp
   ```

## Step 3: Find Your PostgreSQL Username

On macOS, the default PostgreSQL user is usually **your system username**, not `postgres`.

```bash
# Check your system username
whoami

# Try connecting with your username (no password needed for local connections)
psql -d postgres
```

If that works, your username is your system username (likely `sebastien`).

## Step 4: Update .env File

Edit your `.env` file:

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
nano .env
```

Update these lines:
```env
DB_USER=sebastien  # Use your system username, not "postgres"
DB_PASSWORD=       # Leave empty for local connections, or set a password
DB_NAME=rideskope
DB_HOST=localhost
DB_PORT=5432
```

**Important:** On macOS, local PostgreSQL connections usually don't require a password. Leave `DB_PASSWORD` empty or remove it.

## Step 5: Create the Database

```bash
# Connect to PostgreSQL (replace 'sebastien' with your username if different)
psql -d postgres

# Inside psql, create the database
CREATE DATABASE rideskope;

# Exit psql
\q
```

Or in one command:
```bash
createdb rideskope
```

## Step 6: Verify Database Exists

```bash
psql -l | grep rideskope
```

You should see the `rideskope` database listed.

## Step 7: Run Migrations

Apply the database migrations from the `backend` directory:

```bash
# Navigate to backend directory
cd /Users/sebastien/Desktop/Rideskope/backend

# Connect to rideskope database
psql -d rideskope

# Run migrations manually, or use your migration tool
# For now, let's create the basic tables:
```

### Create Users Table

```sql
-- Connect to database
psql -d rideskope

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

-- Index on email for fast lookups
CREATE INDEX IF NOT EXISTS idx_users_email_lower ON users(LOWER(email));
CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_users_account_status ON users(account_status) WHERE account_status = 'active';
```

### Create Refresh Tokens Table

```sql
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

-- Indexes for refresh token lookups
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_token_hash ON refresh_tokens(token_hash);
```

## Step 8: Test Database Connection

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend

# Test connection with node
node -e "
const { Pool } = require('pg');
const pool = new Pool({
  host: 'localhost',
  port: 5432,
  database: 'rideskope',
  user: 'sebastien',  // Replace with your username
  password: ''  // Empty for local
});
pool.query('SELECT NOW()').then(res => {
  console.log('✅ Database connection successful!', res.rows[0]);
  pool.end();
}).catch(err => {
  console.error('❌ Database connection failed:', err.message);
  process.exit(1);
});
"
```

## Step 9: Start the Auth Backend

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
npm run dev
```

You should see:
```
✅ Connected to PostgreSQL database
✅ Rideskope Auth Backend running on http://0.0.0.0:4000
```

## Troubleshooting

### "role postgres does not exist"

**Solution:** Use your system username instead of `postgres`:
```bash
psql -U sebastien -d postgres  # Replace 'sebastien' with your username
```

### "database rideskope does not exist"

**Solution:** Create the database:
```bash
createdb rideskope
# or
psql -d postgres -c "CREATE DATABASE rideskope;"
```

### "password authentication failed"

**Solution:** For local connections, leave password empty in `.env`:
```env
DB_PASSWORD=
```

### "could not connect to server"

**Solution:** Make sure PostgreSQL is running:
```bash
# Check if running
pg_isready

# Start PostgreSQL (Homebrew)
brew services start postgresql@15

# Or start PostgreSQL.app if using the GUI
```

### "relation users does not exist"

**Solution:** Run the migration SQL above to create the tables.

## Quick Setup Script

Here's a quick script to set everything up:

```bash
#!/bin/bash

# Get current username
USERNAME=$(whoami)

# Create database
createdb rideskope 2>/dev/null || echo "Database may already exist"

# Connect and create tables
psql -d rideskope << EOF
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
EOF

echo "✅ Database setup complete!"
echo "Update .env file with: DB_USER=$USERNAME"
```

Save this as `setup-db.sh`, make it executable, and run it:
```bash
chmod +x setup-db.sh
./setup-db.sh
```

