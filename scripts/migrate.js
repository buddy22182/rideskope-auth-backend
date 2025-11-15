import { Pool } from 'pg';
import { readFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';
import dotenv from 'dotenv';

dotenv.config();

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: parseInt(process.env.DB_PORT || '5432'),
  database: process.env.DB_NAME || 'rideskope',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD || '',
  ssl: process.env.NODE_ENV === 'production' ? { rejectUnauthorized: false } : false,
});

// Migration files in order
const migrations = [
  join(__dirname, '../migrations/1_initial_schema.up.sql'),
  join(__dirname, '../migrations/2_subscriptions.up.sql'),
  join(__dirname, '../migrations/3_group_ride_locations.up.sql'),
  join(__dirname, '../migrations/4_optimize_auth_for_scale.up.sql'),
];

async function runMigrations() {
  try {
    console.log('🔄 Starting database migrations...');
    
    // Create migrations tracking table if it doesn't exist
    await pool.query(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        version INTEGER PRIMARY KEY,
        applied_at TIMESTAMP NOT NULL DEFAULT NOW()
      )
    `);

    for (const migrationPath of migrations) {
      const migrationSQL = readFileSync(migrationPath, 'utf-8');
      const version = parseInt(migrationPath.match(/\d+/)[0]);

      // Check if migration already applied
      const result = await pool.query(
        'SELECT version FROM schema_migrations WHERE version = $1',
        [version]
      );

      if (result.rows.length > 0) {
        console.log(`⏭️  Migration ${version} already applied, skipping...`);
        continue;
      }

      console.log(`📝 Running migration ${version}...`);
      await pool.query(migrationSQL);
      
      // Record migration
      await pool.query(
        'INSERT INTO schema_migrations (version) VALUES ($1)',
        [version]
      );
      
      console.log(`✅ Migration ${version} completed`);
    }

    console.log('✅ All migrations completed successfully!');
    await pool.end();
  } catch (error) {
    console.error('❌ Migration failed:', error);
    process.exit(1);
  }
}

runMigrations();

