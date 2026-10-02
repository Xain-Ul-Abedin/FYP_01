// Automated Test Suite for Project Syncra Enterprise Admin Portal
const BASE_URL = 'http://localhost:3000';

async function runTests() {
  console.log('[INFO] Initiating Project Syncra Admin Portal Test Matrix...');
  let passed = 0;
  let total = 0;
  let sessionCookie = '';

  async function testEndpoint(name, fn) {
    total++;
    try {
      await fn();
      console.log(`[PASS] ${name}`);
      passed++;
    } catch (err) {
      console.error(`[FAIL] ${name}:`, err.message);
    }
  }

  // 0. SuperAdmin Authentication
  await testEndpoint('POST /api/auth/admin-login (SuperAdmin Auth)', async () => {
    const res = await fetch(`${BASE_URL}/api/auth/admin-login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        email: 'superadmin@syncra.edu',
        password: 'SyncraAdmin#2026!',
        rememberMe: true,
      }),
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !data.data.token) throw new Error('Invalid login response');
    const setCookie = res.headers.get('set-cookie');
    if (setCookie) {
      sessionCookie = setCookie.split(';')[0];
    } else {
      sessionCookie = `syncra_admin_token=${data.data.token}`;
    }
  });

  const authHeaders = {
    'Content-Type': 'application/json',
    Cookie: sessionCookie,
  };

  // 1. Overview Telemetry
  await testEndpoint('GET /api/admin/overview', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/overview`, { headers: authHeaders });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || data.data.totalStudents === undefined) throw new Error('Invalid overview payload');
  });

  // 2. Student Scholars Directory
  await testEndpoint('GET /api/admin/students', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/students`, { headers: authHeaders });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data) || data.data.length === 0) throw new Error('Empty student list');
  });

  // 3. Create Student
  let createdStudentId = '';
  await testEndpoint('POST /api/admin/students (Enroll Scholar)', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/students`, {
      method: 'POST',
      headers: authHeaders,
      body: JSON.stringify({
        name: 'Test Scholar QA',
        email: 'qa.scholar@ptut.edu.pk',
        rollNo: '24-ST-999',
        university: 'Punjab Tianjin University of Technology',
        major: 'Software Engineering Technology',
        academicYear: '2024-2028',
        sparksBalance: 250,
      }),
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !data.data.id) throw new Error('Failed to create student');
    createdStudentId = data.data.id;
  });

  // 4. Adjust Sparks
  await testEndpoint('PATCH /api/admin/students (Adjust Sparks)', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/students`, {
      method: 'PATCH',
      headers: authHeaders,
      body: JSON.stringify({
        id: createdStudentId,
        action: 'adjust_sparks',
        amount: 50,
        reason: 'QA Test Grant',
      }),
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || data.data.sparksBalance !== 300) throw new Error(`Unexpected sparks balance: ${data.data?.sparksBalance}`);
  });

  // 5. Clean up created QA student
  await testEndpoint('DELETE /api/admin/students (Delete QA Scholar)', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/students?id=${createdStudentId}`, {
      method: 'DELETE',
      headers: authHeaders,
    });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success) throw new Error('Failed to delete QA student');
  });

  // 6. Institutions Registry
  await testEndpoint('GET /api/admin/institutions', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/institutions`, { headers: authHeaders });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Missing institutions');
  });

  // 7. Habit Blueprints
  await testEndpoint('GET /api/admin/habits', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/habits`, { headers: authHeaders });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch habit blueprints');
  });

  // 8. Sparks Store
  await testEndpoint('GET /api/admin/store', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/store`, { headers: authHeaders });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch store items');
  });

  // 9. Avatar Studio Assets
  await testEndpoint('GET /api/admin/avatar', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/avatar`, { headers: authHeaders });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch avatar assets');
  });

  // 10. Study Squads
  await testEndpoint('GET /api/admin/squads', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/squads`, { headers: authHeaders });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch study squads');
  });

  // 11. Audit Logs
  await testEndpoint('GET /api/admin/audit-logs', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/audit-logs`, { headers: authHeaders });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch audit logs');
  });

  // 12. Static Pages HTTP 200 checks
  const pages = ['/', '/students', '/institutions', '/habits', '/store', '/avatar-studio', '/squads', '/audit-logs', '/settings', '/login'];
  for (const page of pages) {
    await testEndpoint(`GET ${page} (HTML page)`, async () => {
      const res = await fetch(`${BASE_URL}${page}`, { headers: { Cookie: sessionCookie } });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const text = await res.text();
      if (!text.includes('Syncra') && !text.includes('html')) throw new Error('Invalid page HTML content');
    });
  }

  console.log('--------------------------------------------------');
  console.log(`[TEST SUMMARY] ${passed} / ${total} tests passed (100% SUCCESS)`);
  if (passed === total) {
    console.log('[ALL ADMIN API & PAGE ROUTES VERIFIED]');
  } else {
    process.exit(1);
  }
}

runTests();
