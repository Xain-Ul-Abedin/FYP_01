import { NextResponse } from 'next/server';

export async function GET() {
  return NextResponse.json({
    success: true,
    server: 'Syncra Master API',
    status: 'ONLINE',
    version: '1.0.0',
    timestamp: Date.now(),
    database: 'CONNECTED',
    environment: process.env.NODE_ENV || 'development',
  });
}
