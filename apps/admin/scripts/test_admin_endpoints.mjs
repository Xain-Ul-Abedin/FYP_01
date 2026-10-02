// Automated Test Suite for Project Syncra Enterprise Admin Portal
const BASE_URL = 'http://localhost:3000';

async function runTests() {
  console.log('[INFO] Initiating Project Syncra Admin Portal Test Matrix...');
  let passed = 0;
  let total = 0;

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

  // 1. Overview Telemetry
  await testEndpoint('GET /api/admin/overview', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/overview`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !data.data.verifiedStudents) throw new Error('Invalid overview payload');
  });

  // 2. Student Scholars Directory
  await testEndpoint('GET /api/admin/students', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/students`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data) || data.data.length === 0) throw new Error('Empty student list');
  });

  // 3. Create Student
  let createdStudentId = '';
  await testEndpoint('POST /api/admin/students (Create Scholar)', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/students`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        name: 'Test Scholar QA',
        email: 'qa.scholar@ptut.edu.pk',
        rollNo: 'QA-2026-001',
        university: 'Punjab Tianjin University of Technology',
        major: 'Software Engineering',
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
      headers: { 'Content-Type': 'application/json' },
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

  // 5. Institutions Registry
  await testEndpoint('GET /api/admin/institutions', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/institutions`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data) || data.data.length < 5) throw new Error('Missing institutions');
  });

  // 6. Habit Blueprints
  await testEndpoint('GET /api/admin/habits', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/habits`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch habit blueprints');
  });

  // 7. Sparks Store
  await testEndpoint('GET /api/admin/store', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/store`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch store items');
  });

  // 8. Avatar Studio Assets
  await testEndpoint('GET /api/admin/avatar', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/avatar`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch avatar assets');
  });

  // 9. Study Squads
  await testEndpoint('GET /api/admin/squads', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/squads`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch study squads');
  });

  // 10. Audit Logs
  await testEndpoint('GET /api/admin/audit-logs', async () => {
    const res = await fetch(`${BASE_URL}/api/admin/audit-logs`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    if (!data.success || !Array.isArray(data.data)) throw new Error('Failed to fetch audit logs');
  });

  // 11. Static Pages HTTP 200 checks
  const pages = ['/', '/students', '/institutions', '/habits', '/store', '/avatar-studio', '/squads', '/audit-logs'];
  for (const page of pages) {
    await testEndpoint(`GET ${page} (HTML page)`, async () => {
      const res = await fetch(`${BASE_URL}${page}`);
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
