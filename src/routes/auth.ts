import express, { Request, Response } from 'express';
import bcrypt from 'bcryptjs';
import crypto from 'crypto';
import pool from '../config/database.js';
import { generateAccessToken, generateRefreshToken, verifyRefreshToken, getAccessTokenExpiry, getRefreshTokenExpiry } from '../config/jwt.js';
import { isValidEmail, normalizeEmail, isValidPassword } from '../utils/validation.js';
import { authenticateToken, AuthRequest } from '../middleware/auth.js';

const router = express.Router();

const BCRYPT_ROUNDS = 12;

// Helper function to hash refresh token for storage
function hashRefreshToken(token: string): string {
  return crypto.createHash('sha256').update(token).digest('hex');
}

// Sign Up
router.post('/auth/signup', async (req: Request, res: Response) => {
  try {
    const { email, password, name } = req.body;

    // Validate input
    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password are required' });
    }

    // Normalize and validate email
    const normalizedEmail = normalizeEmail(email);
    if (!isValidEmail(normalizedEmail)) {
      return res.status(400).json({ error: 'Invalid email format' });
    }

    // Validate password
    const passwordValidation = isValidPassword(password);
    if (!passwordValidation.valid) {
      return res.status(400).json({ error: passwordValidation.error || 'Invalid password' });
    }

    // Check if user already exists
    const existingUser = await pool.query(
      'SELECT id FROM users WHERE LOWER(email) = $1',
      [normalizedEmail]
    );

    if (existingUser.rows.length > 0) {
      return res.status(409).json({ error: 'User with this email already exists' });
    }

    // Hash password
    const passwordHash = await bcrypt.hash(password, BCRYPT_ROUNDS);

    // Create user
    const result = await pool.query(
      `INSERT INTO users (email, name, password_hash, account_status)
       VALUES ($1, $2, $3, 'active')
       RETURNING id, email, name, profile_image_url, created_at`,
      [normalizedEmail, name || null, passwordHash]
    );

    const user = result.rows[0];

    // Generate tokens
    const accessToken = generateAccessToken({ userId: user.id, email: user.email });
    const refreshToken = generateRefreshToken();
    const refreshTokenHash = hashRefreshToken(refreshToken);
    const refreshTokenExpiry = getRefreshTokenExpiry();

    // Store refresh token (use refresh_tokens table from migration)
    await pool.query(
      `INSERT INTO refresh_tokens (user_id, token_hash, expires_at)
       VALUES ($1, $2, $3)
       ON CONFLICT (token_hash) DO NOTHING`,
      [user.id, refreshTokenHash, refreshTokenExpiry]
    );

    res.status(201).json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name || undefined,
        profileImageURL: user.profile_image_url || undefined,
        createdAt: user.created_at.toISOString(),
      },
      accessToken,
      refreshToken,
      expiresIn: getAccessTokenExpiry(),
    });
  } catch (error: any) {
    console.error('Signup error:', error);
    res.status(500).json({ error: 'Failed to create account', details: error.message });
  }
});

// Sign In
router.post('/auth/signin', async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;

    console.log('🔐 Sign in attempt:', { email, passwordLength: password?.length });

    // Validate input
    if (!email || !password) {
      console.log('❌ Missing email or password');
      return res.status(400).json({ error: 'Email and password are required' });
    }

    // Normalize email
    const normalizedEmail = normalizeEmail(email);
    console.log('📧 Normalized email:', normalizedEmail);

    // Find user
    const result = await pool.query(
      'SELECT id, email, name, profile_image_url, password_hash, account_status, created_at FROM users WHERE LOWER(email) = $1',
      [normalizedEmail]
    );

    if (result.rows.length === 0) {
      console.log('❌ User not found:', normalizedEmail);
      return res.status(401).json({ error: 'Invalid email or password' });
    }

    const user = result.rows[0];
    console.log('✅ User found:', user.email, 'Account status:', user.account_status);

    // Check account status
    if (user.account_status !== 'active') {
      console.log('❌ Account not active:', user.account_status);
      return res.status(403).json({ error: 'Account is not active' });
    }

    // Verify password
    console.log('🔑 Verifying password...');
    const passwordValid = await bcrypt.compare(password, user.password_hash);
    console.log('🔑 Password valid:', passwordValid);
    
    if (!passwordValid) {
      console.log('❌ Invalid password for user:', normalizedEmail);
      return res.status(401).json({ error: 'Invalid email or password' });
    }
    
    console.log('✅ Password verified for user:', normalizedEmail);

    // Generate tokens
    const accessToken = generateAccessToken({ userId: user.id, email: user.email });
    const refreshToken = generateRefreshToken();
    const refreshTokenHash = hashRefreshToken(refreshToken);
    const refreshTokenExpiry = getRefreshTokenExpiry();

    // Store refresh token (use refresh_tokens table from migration)
    await pool.query(
      `INSERT INTO refresh_tokens (user_id, token_hash, expires_at)
       VALUES ($1, $2, $3)
       ON CONFLICT (token_hash) DO NOTHING`,
      [user.id, refreshTokenHash, refreshTokenExpiry]
    );

    res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name || undefined,
        profileImageURL: user.profile_image_url || undefined,
        createdAt: user.created_at.toISOString(),
      },
      accessToken,
      refreshToken,
      expiresIn: getAccessTokenExpiry(),
    });
  } catch (error: any) {
    console.error('Signin error:', error);
    res.status(500).json({ error: 'Failed to sign in', details: error.message });
  }
});

// Refresh Token
router.post('/auth/refresh', async (req: Request, res: Response) => {
  try {
    const { refreshToken } = req.body;

    if (!refreshToken) {
      return res.status(400).json({ error: 'Refresh token is required' });
    }

    // Verify refresh token
    if (!verifyRefreshToken(refreshToken)) {
      return res.status(401).json({ error: 'Invalid refresh token' });
    }

    // Find refresh token in database
    const refreshTokenHash = hashRefreshToken(refreshToken);
    const result = await pool.query(
      `SELECT user_id, expires_at FROM refresh_tokens 
       WHERE token_hash = $1 AND expires_at > NOW()`,
      [refreshTokenHash]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'Invalid or expired refresh token' });
    }

    const { user_id, expires_at } = result.rows[0];

    // Get user
    const userResult = await pool.query(
      'SELECT id, email FROM users WHERE id = $1',
      [user_id]
    );

    if (userResult.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    const user = userResult.rows[0];

    // Generate new tokens
    const accessToken = generateAccessToken({ userId: user.id, email: user.email });
    const newRefreshToken = generateRefreshToken();
    const newRefreshTokenHash = hashRefreshToken(newRefreshToken);
    const newRefreshTokenExpiry = getRefreshTokenExpiry();

    // Delete old refresh token and store new one
    await pool.query('DELETE FROM refresh_tokens WHERE token_hash = $1', [refreshTokenHash]);
    await pool.query(
      `INSERT INTO refresh_tokens (user_id, token_hash, expires_at)
       VALUES ($1, $2, $3)
       ON CONFLICT (token_hash) DO NOTHING`,
      [user.id, newRefreshTokenHash, newRefreshTokenExpiry]
    );

    res.json({
      accessToken,
      refreshToken: newRefreshToken,
      expiresIn: getAccessTokenExpiry(),
    });
  } catch (error: any) {
    console.error('Refresh token error:', error);
    res.status(500).json({ error: 'Failed to refresh token', details: error.message });
  }
});

// Sign Out
router.post('/auth/signout', async (req: Request, res: Response) => {
  try {
    const { refreshToken } = req.body;

    if (refreshToken) {
      const refreshTokenHash = hashRefreshToken(refreshToken);
      await pool.query('DELETE FROM refresh_tokens WHERE token_hash = $1', [refreshTokenHash]);
    }

    res.json({ success: true });
  } catch (error: any) {
    console.error('Signout error:', error);
    res.status(500).json({ error: 'Failed to sign out', details: error.message });
  }
});

// Get Profile (protected route)
router.get('/auth/profile', authenticateToken, async (req: AuthRequest, res: Response) => {
  try {
    const userId = req.user?.userId;

    if (!userId) {
      return res.status(401).json({ error: 'Unauthorized' });
    }

    const result = await pool.query(
      'SELECT id, email, name, profile_image_url, created_at FROM users WHERE id = $1',
      [userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    const user = result.rows[0];

    res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name || undefined,
        profileImageURL: user.profile_image_url || undefined,
        createdAt: user.created_at.toISOString(),
      },
    });
  } catch (error: any) {
    console.error('Get profile error:', error);
    res.status(500).json({ error: 'Failed to get profile', details: error.message });
  }
});

export default router;

