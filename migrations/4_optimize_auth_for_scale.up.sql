-- Optimize authentication for 50,000+ users
-- Add indexes for fast email lookups and user queries

-- Index on email for fast authentication lookups (already unique, but explicit index helps)
CREATE INDEX IF NOT EXISTS idx_users_email_lower ON users(LOWER(email));

-- Index on created_at for analytics and user growth queries
CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at DESC);

-- Index on updated_at for tracking user activity
CREATE INDEX IF NOT EXISTS idx_users_updated_at ON users(updated_at DESC);

-- Add last_login timestamp for tracking active users
ALTER TABLE users ADD COLUMN IF NOT EXISTS last_login TIMESTAMP;

-- Index on last_login for finding active users
CREATE INDEX IF NOT EXISTS idx_users_last_login ON users(last_login DESC) WHERE last_login IS NOT NULL;

-- Add email_verified flag for future email verification feature
ALTER TABLE users ADD COLUMN IF NOT EXISTS email_verified BOOLEAN NOT NULL DEFAULT false;

-- Add index on email_verified for filtering verified users
CREATE INDEX IF NOT EXISTS idx_users_email_verified ON users(email_verified) WHERE email_verified = true;

-- Add account_status for managing user accounts (active, suspended, deleted)
ALTER TABLE users ADD COLUMN IF NOT EXISTS account_status TEXT NOT NULL DEFAULT 'active';

-- Index on account_status for filtering active users
CREATE INDEX IF NOT EXISTS idx_users_account_status ON users(account_status) WHERE account_status = 'active';

-- Add failed_login_attempts for security
ALTER TABLE users ADD COLUMN IF NOT EXISTS failed_login_attempts INTEGER NOT NULL DEFAULT 0;

-- Add locked_until for account lockout after failed attempts
ALTER TABLE users ADD COLUMN IF NOT EXISTS locked_until TIMESTAMP;

-- Index on locked_until for finding locked accounts
CREATE INDEX IF NOT EXISTS idx_users_locked_until ON users(locked_until) WHERE locked_until IS NOT NULL;

-- Create refresh tokens table for secure token management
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

-- Clean up expired refresh tokens periodically (this will be done by application logic)
-- Add constraint to ensure expires_at is in the future when created
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'check_expires_future'
    ) THEN
        ALTER TABLE refresh_tokens ADD CONSTRAINT check_expires_future 
            CHECK (expires_at > created_at);
    END IF;
END $$;

