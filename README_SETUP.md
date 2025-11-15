# PostgreSQL Setup - Quick Guide

## Problem

You're seeing:
- `psql: command not found` - PostgreSQL is not installed
- `role "postgres" does not exist` - Wrong username
- `database "rideskope" does not exist` - Database needs to be created

## Solution: Run the Setup Script

I've created an automated setup script that will:
1. ✅ Install Homebrew (if needed)
2. ✅ Install PostgreSQL
3. ✅ Start PostgreSQL
4. ✅ Create the database
5. ✅ Create all tables
6. ✅ Update .env file with correct credentials

### Run the Setup Script

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
./SIMPLE_SETUP.sh
```

This script will do everything automatically!

## Manual Setup (if script doesn't work)

### Step 1: Install Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Step 2: Install PostgreSQL

```bash
brew install postgresql@15
brew services start postgresql@15
```

### Step 3: Add PostgreSQL to PATH

```bash
# Add to ~/.zprofile
echo 'export PATH="/opt/homebrew/opt/postgresql@15/bin:$PATH"' >> ~/.zprofile
source ~/.zprofile
```

### Step 4: Run Database Setup

```bash
cd /Users/sebastien/Desktop/Rideskope/auth-backend
./setup-db.sh
```

## Alternative: Use PostgreSQL.app (GUI)

1. Download: https://postgresapp.com/
2. Install and launch
3. Click "Initialize"
4. Add to PATH:
   ```bash
   echo 'export PATH="/Applications/Postgres.app/Contents/Versions/latest/bin:$PATH"' >> ~/.zprofile
   source ~/.zprofile
   ```
5. Run setup: `./setup-db.sh`

## After Setup

1. **Verify .env file:**
   ```bash
   cat .env
   ```
   Should show:
   ```
   DB_USER=sebastien  # Your username
   DB_PASSWORD=       # Empty
   ```

2. **Start the server:**
   ```bash
   npm run dev
   ```

3. **Test the API:**
   ```bash
   curl http://localhost:4000/health
   ```

## Troubleshooting

**Script fails:**
- Run manually step by step
- Check error messages
- See `INSTALL_POSTGRESQL.md` for detailed instructions

**Still can't connect:**
- Check PostgreSQL is running: `pg_isready`
- Check database exists: `psql -l | grep rideskope`
- Check .env file has correct username

## Need Help?

See detailed guides:
- `INSTALL_POSTGRESQL.md` - Complete installation guide
- `POSTGRESQL_SETUP.md` - Database setup guide
- `QUICK_SETUP.md` - Quick reference

