# Install PostgreSQL on macOS

## Option 1: Install Using Homebrew (Recommended)

### Step 1: Install Homebrew (if not installed)

```bash
# Check if Homebrew is installed
which brew

# If not installed, run:
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Follow the on-screen instructions
# You may need to add Homebrew to your PATH
```

### Step 2: Install PostgreSQL

```bash
# Install PostgreSQL
brew install postgresql@15

# Start PostgreSQL service
brew services start postgresql@15
```

### Step 3: Add PostgreSQL to PATH (if needed)

```bash
# Add to your ~/.zshrc or ~/.bash_profile
echo 'export PATH="/opt/homebrew/opt/postgresql@15/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc

# Or if using Intel Mac:
echo 'export PATH="/usr/local/opt/postgresql@15/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### Step 4: Verify Installation

```bash
# Check PostgreSQL version
psql --version

# Check if PostgreSQL is running
pg_isready

# You should see: /tmp/.s.PGSQL.5432: accepting connections
```

## Option 2: Install Using PostgreSQL.app (GUI - Easier)

### Step 1: Download PostgreSQL.app

1. Go to: https://postgresapp.com/
2. Download the latest version
3. Drag to Applications folder
4. Launch PostgreSQL.app
5. Click "Initialize" to create a new server

### Step 2: Add PostgreSQL to PATH

```bash
# Add to your ~/.zshrc or ~/.bash_profile
echo 'export PATH="/Applications/Postgres.app/Contents/Versions/latest/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### Step 3: Verify Installation

```bash
# Check PostgreSQL version
psql --version

# Connect to PostgreSQL
psql -d postgres
```

## Step 5: Create Database and Tables

After PostgreSQL is installed, run the setup script:

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
./setup-db.sh
```

Or manually:

### Create Database

```bash
# Create the database
createdb rideskope

# Verify it exists
psql -l | grep rideskope
```

### Create Tables

```bash
# Connect to the database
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

-- Indexes for users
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

-- Indexes for refresh_tokens
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_token_hash ON refresh_tokens(token_hash);

-- Exit psql
\q
```

## Step 6: Update .env File

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
nano .env
```

Update these lines:
```env
DB_USER=sebastien  # Your system username (from 'whoami' command)
DB_PASSWORD=       # Leave empty for local connections
DB_NAME=rideskope
DB_HOST=localhost
DB_PORT=5432
```

**Important:** On macOS, your PostgreSQL username is usually your **system username** (not `postgres`). To find it:
```bash
whoami
```

## Step 7: Test Connection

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

### "psql: command not found"

**Solution:** PostgreSQL is not installed or not in PATH.

1. Install PostgreSQL (see options above)
2. Add to PATH (see step 3 in installation)

### "role postgres does not exist"

**Solution:** Use your system username, not `postgres`.

```bash
# Find your username
whoami

# Use it in .env
DB_USER=sebastien  # Your username
```

### "database rideskope does not exist"

**Solution:** Create the database.

```bash
createdb rideskope
```

### "password authentication failed"

**Solution:** Leave password empty for local connections.

```env
DB_PASSWORD=
```

### "could not connect to server"

**Solution:** Start PostgreSQL.

```bash
# Homebrew
brew services start postgresql@15

# Or launch PostgreSQL.app
```

## Quick Installation Commands

```bash
# Install Homebrew (if needed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install PostgreSQL
brew install postgresql@15

# Start PostgreSQL
brew services start postgresql@15

# Add to PATH
echo 'export PATH="/opt/homebrew/opt/postgresql@15/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc

# Verify
psql --version

# Create database
createdb rideskope

# Run setup script
cd /Users/sebastien/Desktop/Rideskope/auth-backend
./setup-db.sh
```

## Next Steps

After PostgreSQL is installed and database is created:

1. ✅ Update `.env` file with correct `DB_USER` (your username)
2. ✅ Start the server: `npm run dev`
3. ✅ Test the API: `curl http://localhost:4000/health`

