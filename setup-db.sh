#!/bin/bash

# PostgreSQL Setup Script for Rideskope Auth Backend

echo "🚀 Setting up PostgreSQL database for Rideskope..."

# Get current username
USERNAME=$(whoami)
echo "📝 Detected username: $USERNAME"

# Check if PostgreSQL is running
if ! pg_isready > /dev/null 2>&1; then
    echo "❌ PostgreSQL is not running!"
    echo "   Please start PostgreSQL:"
    echo "   - Homebrew: brew services start postgresql@15"
    echo "   - Or launch PostgreSQL.app"
    exit 1
fi

echo "✅ PostgreSQL is running"

# Create database (ignore error if it already exists)
echo "📦 Creating database 'rideskope'..."
createdb rideskope 2>/dev/null && echo "✅ Database created" || echo "ℹ️  Database may already exist"

# Create tables
echo "📊 Creating tables..."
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

-- Indexes for users table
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

-- Indexes for refresh_tokens table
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

# Update .env file
echo "📝 Updating .env file..."
if [ -f .env ]; then
    # Update DB_USER
    sed -i.bak "s/^DB_USER=.*/DB_USER=$USERNAME/" .env
    # Update DB_PASSWORD to empty (no password needed for local)
    sed -i.bak "s/^DB_PASSWORD=.*/DB_PASSWORD=/" .env
    echo "✅ .env file updated"
    echo "   DB_USER=$USERNAME"
    echo "   DB_PASSWORD=(empty)"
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
echo "✅ Database setup complete!"
echo ""
echo "Next steps:"
echo "1. Start the server: npm run dev"
echo "2. Test the API: curl http://localhost:4000/health"
echo ""

