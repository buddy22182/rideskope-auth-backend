# Quick PostgreSQL Setup

## Option 1: Automated Setup (Recommended)

Run the setup script:

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
./setup-db.sh
```

This script will:
- ✅ Check if PostgreSQL is running
- ✅ Create the `rideskope` database
- ✅ Create all required tables
- ✅ Update your `.env` file with correct credentials

## Option 2: Manual Setup

### Step 1: Find Your PostgreSQL Username

On macOS, it's usually your system username:

```bash
whoami
```

### Step 2: Check if PostgreSQL is Running

```bash
pg_isready
```

If not running, start it:
```bash
# Homebrew
brew services start postgresql@15

# Or launch PostgreSQL.app
```

### Step 3: Create Database

```bash
createdb rideskope
```

### Step 4: Create Tables

```bash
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
```

Exit psql:
```sql
\q
```

### Step 5: Update .env File

```bash
nano .env
```

Update these lines:
```env
DB_USER=sebastien  # Your system username
DB_PASSWORD=       # Leave empty for local
```

## Step 6: Test Connection

```bash
npm run dev
```

You should see:
```
✅ Connected to PostgreSQL database
✅ Rideskope Auth Backend running on http://0.0.0.0:4000
```

## Troubleshooting

**"role postgres does not exist"**
- Use your system username, not `postgres`
- Update `.env`: `DB_USER=sebastien` (your username)

**"database rideskope does not exist"**
- Run: `createdb rideskope`

**"password authentication failed"**
- Leave `DB_PASSWORD=` empty in `.env` for local connections

**"could not connect to server"**
- Start PostgreSQL: `brew services start postgresql@15`
- Or launch PostgreSQL.app

## Install PostgreSQL (if not installed)

```bash
# Install Homebrew (if needed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install PostgreSQL
brew install postgresql@15

# Start PostgreSQL
brew services start postgresql@15
```

Or download PostgreSQL.app: https://postgresapp.com/

