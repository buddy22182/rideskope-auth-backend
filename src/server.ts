import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import os from 'os';
import authRoutes from './routes/auth.js';

dotenv.config();

const app = express();
const PORT = process.env.PORT || 4000;

// Request logging middleware (must be before routes)
app.use((req, res, next) => {
  console.log(`📥 ${req.method} ${req.path} from ${req.ip || req.headers['x-forwarded-for'] || 'unknown'}`);
  next();
});

// Middleware
app.use(cors({
  origin: '*', // Allow all origins for development
  credentials: false
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Routes
app.use('/', authRoutes);

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Rideskope Auth Backend is running' });
});

// Helper function to get network IP
function getNetworkIP(): string {
  const networkInterfaces = os.networkInterfaces();
  
  for (const interfaceName in networkInterfaces) {
    const interfaces = networkInterfaces[interfaceName];
    if (interfaces) {
      for (const iface of interfaces) {
        // Skip internal (loopback) and non-IPv4 addresses
        if (iface.family === 'IPv4' && !iface.internal) {
          return iface.address;
        }
      }
    }
  }
  return 'localhost';
}

// Start server
const server = app.listen(PORT, process.env.NODE_ENV === 'production' ? '0.0.0.0' : '0.0.0.0', () => {
  if (process.env.NODE_ENV === 'production') {
    console.log(`✅ Rideskope Auth Backend running in production mode`);
    console.log(`   Health check: ${process.env.RAILWAY_PUBLIC_DOMAIN || 'https://your-app.railway.app'}/health`);
  } else {
    const networkIP = getNetworkIP();
    console.log(`✅ Rideskope Auth Backend running on http://0.0.0.0:${PORT}`);
    console.log(`   Local access: http://localhost:${PORT}/health`);
    console.log(`   Network access: http://${networkIP}:${PORT}/health`);
    console.log(`   Sign up: POST http://${networkIP}:${PORT}/auth/signup`);
    console.log(`   Sign in: POST http://${networkIP}:${PORT}/auth/signin`);
    console.log(`\n📱 For iPhone access:`);
    console.log(`   1. Make sure iPhone and Mac are on the same Wi-Fi network`);
    console.log(`   2. Update AuthService.swift baseURL to: http://${networkIP}:${PORT}`);
    console.log(`   3. If connection fails:`);
    console.log(`      - Check Mac firewall: System Settings > Network > Firewall`);
    console.log(`      - Allow incoming connections on port ${PORT}`);
    console.log(`      - Verify both devices are on the same Wi-Fi network`);
  }
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM signal received: closing HTTP server');
  server.close(() => {
    console.log('HTTP server closed');
  });
});

