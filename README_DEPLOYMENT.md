# 🚀 Quick Deployment Checklist

## Before Deploying

- [ ] Push code to GitHub
- [ ] Create Railway/Render account
- [ ] Generate JWT secrets (see below)

## Generate JWT Secrets

Run this command to generate secure secrets:
```bash
node -e "console.log('JWT_SECRET=' + require('crypto').randomBytes(32).toString('hex'))"
node -e "console.log('JWT_REFRESH_SECRET=' + require('crypto').randomBytes(32).toString('hex'))"
```

## Deployment Steps

1. **Deploy to Railway:**
   - Go to [railway.app](https://railway.app)
   - New Project → Deploy from GitHub
   - Add PostgreSQL database
   - Set environment variables (see DEPLOYMENT.md)
   - Run migrations: `railway run npm run migrate`

2. **Update iOS App:**
   - Open `Rideskope/Services/AuthService.swift`
   - Replace baseURL with your Railway URL

3. **Test:**
   - Test health endpoint
   - Test sign up/sign in
   - Test from iOS app

## Environment Variables Needed

```
NODE_ENV=production
PORT=4000
DB_HOST=${{Postgres.PGHOST}}
DB_PORT=${{Postgres.PGPORT}}
DB_NAME=${{Postgres.PGDATABASE}}
DB_USER=${{Postgres.PGUSER}}
DB_PASSWORD=${{Postgres.PGPASSWORD}}
JWT_SECRET=<generated-secret>
JWT_REFRESH_SECRET=<generated-secret>
```

See `DEPLOYMENT.md` for detailed instructions.

