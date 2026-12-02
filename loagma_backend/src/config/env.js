import dotenv from 'dotenv';

dotenv.config();

const maxFileSizeMb = Number(process.env.MAX_FILE_SIZE_MB || 5);

export const env = {
  port: Number(process.env.PORT || 5000),
  nodeEnv: process.env.NODE_ENV || 'development',
  mongodbUri:
    process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/loagma_hiring',
  clientUrl: process.env.CLIENT_URL || 'http://localhost:8080',
  adminId: process.env.ADMIN_ID || '670000000000000000000001',
  maxFileSizeMb,
  maxFileSizeBytes: maxFileSizeMb * 1024 * 1024,
};
