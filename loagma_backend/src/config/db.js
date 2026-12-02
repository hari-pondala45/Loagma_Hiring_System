import mongoose from 'mongoose';
import { env } from './env.js';

let handlersRegistered = false;

/**
 * Connects to MongoDB via Mongoose using MONGODB_URI from environment config.
 * Exits the process gracefully if the initial connection fails.
 */
export async function connectDB() {
  try {
    mongoose.set('strictQuery', true);

    const conn = await mongoose.connect(env.mongodbUri, {
      serverSelectionTimeoutMS: 10000,
    });

    console.log(
      `[DB] MongoDB connected: ${conn.connection.host}/${conn.connection.name}`
    );

    mongoose.connection.on('error', (err) => {
      console.error('[DB] Runtime MongoDB error:', err.message);
    });

    mongoose.connection.on('disconnected', () => {
      console.warn('[DB] MongoDB disconnected.');
    });

    registerShutdownHandlers();
    return conn;
  } catch (error) {
    console.error('[DB] Initial MongoDB connection failed:', error.message);
    process.exit(1);
  }
}

export async function disconnectDB() {
  if (mongoose.connection.readyState !== 0) {
    await mongoose.connection.close();
    console.log('[DB] MongoDB connection closed cleanly.');
  }
}

function registerShutdownHandlers() {
  if (handlersRegistered) return;
  handlersRegistered = true;

  const gracefulShutdown = async (signal) => {
    console.log(`\n[Server] Received ${signal}. Closing MongoDB connection...`);
    try {
      await disconnectDB();
      process.exit(0);
    } catch (error) {
      console.error('[Server] Error during shutdown:', error);
      process.exit(1);
    }
  };

  process.on('SIGINT', () => gracefulShutdown('SIGINT'));
  process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
}
