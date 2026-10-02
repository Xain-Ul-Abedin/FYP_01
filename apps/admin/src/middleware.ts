import { NextResponse } from 'next/server';
import type { NextRequest } from 'next/server';

const ADMIN_COOKIE_NAME = 'syncra_admin_token';

// Routes exempt from admin authentication
const publicRoutes = [
  '/login',
  '/api/auth/admin-login',
  '/api/auth/login',
  '/api/auth/register',
  '/api/auth/otp-dispatch',
  '/api/auth/otp-verify',
  '/api/auth/forgot-password',
  '/api/auth/reset-password',
  '/api/auth/refresh',
  '/api/student/summary',
  '/api/student/habits',
  '/api/store/items',
  '/api/store/purchase',
  '/api/habits/focus-session',
];

export function middleware(request: NextRequest) {
  const { pathname } = request.nextUrl;

  // Handle CORS preflight requests
  if (request.method === 'OPTIONS') {
    const response = new NextResponse(null, { status: 204 });
    response.headers.set('Access-Control-Allow-Origin', '*');
    response.headers.set('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, PATCH, OPTIONS');
    response.headers.set('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With');
    return response;
  }

  // Allow public static assets and next internal assets
  if (
    pathname.startsWith('/_next') ||
    pathname.startsWith('/static') ||
    pathname.startsWith('/favicon.ico') ||
    pathname.includes('.')
  ) {
    return NextResponse.next();
  }

  // Check if public route
  const isPublic = publicRoutes.some((route) => pathname.startsWith(route));
  if (isPublic) {
    return NextResponse.next();
  }

  // Check for admin session cookie or authorization header
  const tokenCookie = request.cookies.get(ADMIN_COOKIE_NAME)?.value;
  const authHeader = request.headers.get('Authorization');
  const hasToken = !!tokenCookie || (!!authHeader && authHeader.startsWith('Bearer '));

  // Protect Admin UI Pages
  if (!hasToken) {
    // If it's an API route, return 401 Unauthorized
    if (pathname.startsWith('/api/admin')) {
      return NextResponse.json(
        { success: false, error: 'Administrative authentication token required' },
        { status: 401 }
      );
    }

    // If it's a browser route, redirect to /login
    const loginUrl = new URL('/login', request.url);
    loginUrl.searchParams.set('redirect', pathname);
    return NextResponse.redirect(loginUrl);
  }

  // If already authenticated and accessing /login, redirect to /
  if (hasToken && pathname === '/login') {
    return NextResponse.redirect(new URL('/', request.url));
  }

  const response = NextResponse.next();
  response.headers.set('Access-Control-Allow-Origin', '*');
  response.headers.set('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, PATCH, OPTIONS');
  response.headers.set('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Requested-With');

  return response;
}

export const config = {
  matcher: [
    /*
     * Match all request paths except:
     * - _next/static (static files)
     * - _next/image (image optimization files)
     * - favicon.ico (favicon file)
     */
    '/((?!_next/static|_next/image|favicon.ico).*)',
  ],
};
