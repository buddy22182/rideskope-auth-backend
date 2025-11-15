# Rideskope Auth Backend - Cloud Deployment Guide

This guide will help you deploy the Rideskope authentication backend to Railway (or similar cloud platform) so it's accessible 24/7, even when your computer is off.

## 🚀 Quick Start: Deploy to Railway

### Prerequisites
1. A GitHub account
2. A Railway account (sign up at [railway.app](https://railway.app) - free tier available)
3. Your backend code pushed to a GitHub repository

### Step 1: Prepare Your Repository

1. **Push your code to GitHub:**
   ```bash
   cd /Users/sebastien/Desktop/Rideskope/auth-backend
   git init
   git add .
   git commit -m "Initial commit: Rideskope auth backend"
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/rideskope-auth-backend.git
   git push -u origin main
   ```

### Step 2: Deploy to Railway

1. **Sign in to Railway:**
   - Go to [railway.app](https://railway.app)
   - Sign in with GitHub

2. **Create a New Project:**
   - Click "New Project"
   - Select "Deploy from GitHub repo"
   - Choose your `rideskope-auth-backend` repository
   - Railway will automatically detect it's a Node.js project

3. **Add PostgreSQL Database:**
   - In your Railway project, click "+ New"
   - Select "Database" → "Add PostgreSQL"
   - Railway will automatically create a PostgreSQL database

4. **Configure Environment Variables:**
   - In your Railway project, go to "Variables" tab
   - Add the following environment variables:

   ```
   NODE_ENV=production
   PORT=4000
   DB_HOST=${{Postgres.PGHOST}}
   DB_PORT=${{Postgres.PGPORT}}
   DB_NAME=${{Postgres.PGDATABASE}}
   DB_USER=${{Postgres.PGUSER}}
   DB_PASSWORD=${{Postgres.PGPASSWORD}}
   JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
   JWT_REFRESH_SECRET=your-super-secret-refresh-key-change-this-in-production
   ```

   **Important:** Replace `JWT_SECRET` and `JWT_REFRESH_SECRET` with strong, random strings. You can generate them using:
   ```bash
   node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
   ```

5. **Run Database Migrations:**
   - Railway will automatically run `npm install` and `npm run build`
   - After deployment, you need to run migrations manually:
   - Go to your service → "Settings" → "Deploy"
   - Add a "Deploy Command": `npm run migrate && npm start`
   - Or run migrations manually via Railway CLI (see below)

### Step 3: Get Your Public URL

1. After deployment, Railway will provide a public URL like:
   `https://rideskope-auth-production.up.railway.app`

2. **Update your iOS app:**
   - Open `Rideskope/Services/AuthService.swift`
   - Update the `baseURL` to use your Railway URL:

   ```swift
   private var baseURL: String {
       #if targetEnvironment(simulator)
       return "http://localhost:4000"
       #else
       // Production: Railway deployment
       return "https://rideskope-auth-production.up.railway.app"
       #endif
   }
   ```

### Step 4: Run Database Migrations

**Option A: Using Railway CLI (Recommended)**
```bash
# Install Railway CLI
npm i -g @railway/cli

# Login
railway login

# Link to your project
railway link

# Run migrations
railway run npm run migrate
```

**Option B: Using Railway Dashboard**
1. Go to your service → "Settings" → "Deploy"
2. Add deploy command: `npm run migrate && npm start`
3. Redeploy your service

**Option C: Manual SQL Execution**
1. Go to your PostgreSQL database in Railway
2. Click "Query" tab
3. Copy and paste the contents of each migration file in order:
   - `migrations/1_initial_schema.up.sql`
   - `migrations/2_subscriptions.up.sql`
   - `migrations/3_group_ride_locations.up.sql`
   - `migrations/4_optimize_auth_for_scale.up.sql`

## 🔧 Alternative: Deploy to Render

If you prefer Render over Railway:

1. **Sign up at [render.com](https://render.com)**

2. **Create a New Web Service:**
   - Connect your GitHub repository
   - Select "Node" as the environment
   - Build command: `npm install && npm run build`
   - Start command: `npm start`

3. **Add PostgreSQL Database:**
   - Create a new PostgreSQL database
   - Note the connection string

4. **Set Environment Variables:**
   - Same as Railway, but use your Render database connection string

5. **Get your public URL:**
   - Render provides: `https://rideskope-auth.onrender.com`

## 🔒 Security Best Practices

1. **Use Strong JWT Secrets:**
   - Generate random 32+ character strings
   - Never commit secrets to Git
   - Use Railway's environment variables

2. **Enable HTTPS:**
   - Railway and Render provide HTTPS automatically
   - Always use `https://` in production

3. **CORS Configuration:**
   - Update CORS settings in `src/server.ts` to only allow your iOS app's domain
   - For now, `origin: '*'` is fine for development

4. **Database Security:**
   - Railway/Render databases are automatically secured
   - Connection strings are encrypted in transit

## 📱 Testing Your Deployment

1. **Test the health endpoint:**
   ```bash
   curl https://your-app.railway.app/health
   ```

2. **Test sign up:**
   ```bash
   curl -X POST https://your-app.railway.app/auth/signup \
     -H "Content-Type: application/json" \
     -d '{"email":"test@example.com","password":"test12345","name":"Test User"}'
   ```

3. **Test sign in:**
   ```bash
   curl -X POST https://your-app.railway.app/auth/signin \
     -H "Content-Type: application/json" \
     -d '{"email":"test@example.com","password":"test12345"}'
   ```

## 🐛 Troubleshooting

### Database Connection Issues
- Verify all environment variables are set correctly
- Check that PostgreSQL service is running in Railway
- Ensure `DB_HOST`, `DB_USER`, `DB_PASSWORD` match your database credentials

### Migration Errors
- Make sure migrations run in order (1, 2, 3, 4)
- Check Railway logs for specific error messages
- Verify database has proper permissions

### Build Failures
- Check that `tsconfig.json` has `"noEmit": false` for production builds
- Verify all dependencies are in `package.json`
- Check Railway build logs for specific errors

### CORS Issues
- Update CORS settings in `src/server.ts`
- Ensure your iOS app uses the correct base URL

## 📊 Monitoring

Railway provides:
- **Logs:** View real-time application logs
- **Metrics:** CPU, memory, and network usage
- **Deployments:** Track deployment history

## 💰 Cost

- **Railway:** Free tier includes $5/month credit (enough for small apps)
- **Render:** Free tier available with some limitations
- **PostgreSQL:** Included in both platforms' free tiers

## 🔄 Updating Your Deployment

1. Push changes to GitHub
2. Railway/Render will automatically redeploy
3. If you need to run new migrations, use Railway CLI or dashboard

## 📞 Support

- Railway Docs: [docs.railway.app](https://docs.railway.app)
- Render Docs: [render.com/docs](https://render.com/docs)

---

**Your backend is now accessible 24/7! 🎉**

