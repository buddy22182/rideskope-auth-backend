#!/bin/bash

# Simple PostgreSQL Setup Script for Rideskope Auth Backend
# This script installs PostgreSQL and sets up the database

set -e  # Exit on error

echo "🚀 Rideskope Auth Backend - PostgreSQL Setup"
echo "=============================================="
echo ""

# Step 1: Check if Homebrew is installed
echo "📦 Step 1: Checking Homebrew installation..."
if ! command -v brew &> /dev/null; then
    echo "❌ Homebrew is not installed"
    echo "   Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH
    if [ -d "/opt/homebrew" ]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -d "/usr/local/Homebrew" ]; then
        echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/usr/local/bin/brew shellenv)"
    fi
else
    echo "✅ Homebrew is installed"
fi

# Step 2: Install PostgreSQL
echo ""
echo "📦 Step 2: Installing PostgreSQL..."
if ! command -v psql &> /dev/null; then
    echo "   Installing PostgreSQL..."
    brew install postgresql@15
    
    # Add PostgreSQL to PATH
    if [ -d "/opt/homebrew/opt/postgresql@15" ]; then
        echo 'export PATH="/opt/homebrew/opt/postgresql@15/bin:$PATH"' >> ~/.zprofile
        export PATH="/opt/homebrew/opt/postgresql@15/bin:$PATH"
    elif [ -d "/usr/local/opt/postgresql@15" ]; then
        echo 'export PATH="/usr/local/opt/postgresql@15/bin:$PATH"' >> ~/.zprofile
        export PATH="/usr/local/opt/postgresql@15/bin:$PATH"
    fi
    
    source ~/.zprofile
else
    echo "✅ PostgreSQL is installed"
fi

# Step 3: Start PostgreSQL
echo ""
echo "🚀 Step 3: Starting PostgreSQL..."
if pg_isready > /dev/null 2>&1; then
    echo "✅ PostgreSQL is already running"
else
    echo "   Starting PostgreSQL service..."
    brew services start postgresql@15
    sleep 2
    if pg_isready > /dev/null 2>&1; then
        echo "✅ PostgreSQL started successfully"
    else
        echo "❌ Failed to start PostgreSQL"
        echo "   Please start it manually: brew services start postgresql@15"
        exit 1
    fi
fi

# Step 4: Get username
USERNAME=$(whoami)
echo ""
echo "👤 Step 4: Detected username: $USERNAME"

# Step 5: Create database
echo ""
echo "📦 Step 5: Creating database 'rideskope'..."
if psql -lqt | cut -d \| -f 1 | grep -qw rideskope; then
    echo "ℹ️  Database 'rideskope' already exists"
else
    createdb rideskope
    echo "✅ Database 'rideskope' created"
fi

# Step 6: Create tables
echo ""
echo "📊 Step 6: Creating tables..."
psql -d rideskope << 'EOF'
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
EOF

if [ $? -eq 0 ]; then
    echo "✅ Tables created successfully"
else
    echo "❌ Error creating tables"
    exit 1
fi

# Step 7: Update .env file
echo ""
echo "📝 Step 7: Updating .env file..."
cd "$(dirname "$0")"

if [ -f .env ]; then
    # Update DB_USER
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' "s/^DB_USER=.*/DB_USER=$USERNAME/" .env
        sed -i '' "s/^DB_PASSWORD=.*/DB_PASSWORD=/" .env
    else
        # Linux
        sed -i "s/^DB_USER=.*/DB_USER=$USERNAME/" .env
        sed -i "s/^DB_PASSWORD=.*/DB_PASSWORD=/" .env
    fi
    echo "✅ .env file updated"
else
    echo "⚠️  .env file not found, creating it..."
    cat > .env << EOF
# Server Configuration
PORT=4000
NODE_ENV=development

# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=rideskope
DB_USER=$USERNAME
DB_PASSWORD=

# JWT Configuration
JWT_SECRET=dev-jwt-secret-key-minimum-32-characters-long-for-security
JWT_REFRESH_SECRET=dev-refresh-secret-key-minimum-32-characters-long-for-security
JWT_ACCESS_TOKEN_EXPIRY=15m
JWT_REFRESH_TOKEN_EXPIRY=7d
EOF
    echo "✅ .env file created"
fi

echo ""
echo "✅ Setup complete!"
echo ""
echo "📋 Summary:"
echo "   - PostgreSQL: Installed and running"
echo "   - Database: rideskope"
echo "   - Username: $USERNAME"
echo "   - Password: (empty for local)"
echo ""
echo "🚀 Next steps:"
echo "   1. Start the server: npm run dev"
echo "   2. Test the API: curl http://localhost:4000/health"
echo "   3. Test signup: curl -X POST http://localhost:4000/auth/signup -H 'Content-Type: application/json' -d '{\"email\":\"test@test.com\",\"password\":\"test12345\"}'"
echo ""

