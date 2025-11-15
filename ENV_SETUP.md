# Environment File Setup

## Quick Setup

The `.env.example` file has been created. Now create your `.env` file:

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
cp .env.example .env
```

## Manual Setup (if copy doesn't work)

Create `.env` file manually:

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

## Update Database Credentials

Edit the `.env` file and update with your actual PostgreSQL credentials:

```bash
# Open in your preferred editor
nano .env
# or
open -e .env
# or
code .env
```

**Important:** Update these values:
- `DB_USER=postgres` - Your PostgreSQL username
- `DB_PASSWORD=postgres` - Your PostgreSQL password
- `DB_NAME=rideskope` - Your database name (should be `rideskope`)
- `DB_HOST=localhost` - Usually `localhost`
- `DB_PORT=5432` - Usually `5432`

## Verify Setup

After creating `.env`, verify it exists:

```bash
ls -la .env
cat .env
```

You should see your environment variables.

## Next Steps

1. ✅ Create `.env` file (you just did this)
2. Update database credentials in `.env`
3. Start the server: `npm run dev`

