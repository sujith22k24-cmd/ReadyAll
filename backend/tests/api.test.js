const test = require("node:test");
const assert = require("node:assert/strict");
const http = require("node:http");
const jwt = require("jsonwebtoken");

process.env.JWT_SECRET = "unit-test-jwt-secret-value-at-least-32-chars";

const { createApp } = require("../src/app");
const { createRateLimiter } = require("../src/middleware/rateLimiter");
const {
  isValidEmail,
  isValidPhone,
  validatePasswordStrength,
  cleanString,
} = require("../src/middleware/validate");
const { buildShareSummary } = require("../src/utils/shareFormatter");
const { computeReadiness } = require("../src/controllers/emergencyCardController");
const { signAccessToken } = require("../src/middleware/auth");

function startTestServer(app) {
  return new Promise((resolve) => {
    const server = http.createServer(app);
    server.listen(0, "127.0.0.1", () => {
      const addr = server.address();
      resolve({
        server,
        baseUrl: `http://127.0.0.1:${addr.port}`,
      });
    });
  });
}

test("Validation helpers enforce email, phone, password, and string rules", () => {
  assert.equal(isValidEmail("user@example.com"), true);
  assert.equal(isValidEmail("bad-email"), false);
  assert.equal(isValidPhone("+91 98765 43210"), true);
  assert.equal(isValidPhone("123"), false);
  assert.equal(validatePasswordStrength("weak"), "Password must be at least 8 characters long.");
  assert.match(validatePasswordStrength("alllowercase1"), /uppercase/);
  assert.equal(validatePasswordStrength("StrongPass123"), null);
  assert.equal(cleanString("  hello  ", 3), "hel");
});

test("JWT signAccessToken encodes sub and role cleanly", () => {
  const token = signAccessToken({ _id: "507f1f77bcf86cd799439011", role: "user" });
  const decoded = jwt.verify(token, process.env.JWT_SECRET);
  assert.equal(decoded.sub, "507f1f77bcf86cd799439011");
  assert.equal(decoded.role, "user");
});

test("Share formatter strictly omits medical/mobility/evacuation fields when disabled", () => {
  const result = buildShareSummary({
    user: { fullName: "Asha Rao", mobileNumber: "+91 98765 43210" },
    card: {
      profile: { fullName: "Asha Rao", bloodType: "O+", criticalAlert: "Uses wheelchair" },
      mobility: { mobilityAids: "Manual wheelchair" },
      medical: { allergies: "Penicillin", conditions: "Asthma" },
      communication: { preferredMethods: "Text messages" },
    },
    evacuationPlans: [
      { locationType: "home", locationName: "Apartment", primaryExit: "North ramp" },
    ],
    contact: {
      shareMobility: false,
      shareMedical: false,
      shareCommunication: true,
      shareEvacuation: false,
    },
  });

  assert.deepEqual(result.includedFields, ["basic_identity", "communication"]);
  assert.match(result.summaryText, /Text messages/);
  assert.doesNotMatch(result.summaryText, /Penicillin/);
  assert.doesNotMatch(result.summaryText, /Asthma/);
  assert.doesNotMatch(result.summaryText, /O\+/);
  assert.doesNotMatch(result.summaryText, /Manual wheelchair/);
  assert.doesNotMatch(result.summaryText, /North ramp/);
});

test("Readiness calculator computes accurate percentage across all 7 sections", () => {
  const empty = computeReadiness({ card: null, plans: [], contactCount: 0 });
  assert.equal(empty.percentage, 0);
  assert.equal(empty.completedSections, 0);
  assert.equal(empty.totalSections, 7);

  const partial = computeReadiness({
    card: {
      profile: { fullName: "Asha" },
      mobility: { mobilityAids: "Wheelchair" },
      medical: {},
      communication: { preferredMethods: "SMS" },
    },
    plans: [{ locationType: "home", primaryExit: "Ramp" }],
    contactCount: 2,
  });
  assert.equal(partial.completedSections, 5);
  assert.equal(partial.percentage, 71);
});

test("Express app reports 503 on health and auth routes when database is disconnected", async () => {
  const app = createApp({ isDbReady: () => false });
  const { server, baseUrl } = await startTestServer(app);
  try {
    const rootRes = await fetch(`${baseUrl}/`);
    assert.equal(rootRes.status, 200);
    const rootJson = await rootRes.json();
    assert.equal(rootJson.success, true);

    const healthRes = await fetch(`${baseUrl}/api/health`);
    assert.equal(healthRes.status, 503);
    const healthJson = await healthRes.json();
    assert.equal(healthJson.server, "Running");
    assert.equal(healthJson.service, "ReadyAll API");
    assert.equal(healthJson.database, "Disconnected");
    assert.equal(healthJson.ready, false);

    const loginRes = await fetch(`${baseUrl}/api/auth/login`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email: "a@example.com", password: "StrongPassword1" }),
    });
    assert.equal(loginRes.status, 503);

    const regRes = await fetch(`${baseUrl}/api/auth/register`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        fullName: "Offline User",
        email: "a@example.com",
        mobileNumber: "+91 90000 00000",
        password: "StrongPassword1",
        acceptedTerms: true,
      }),
    });
    assert.equal(regRes.status, 503);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
});

test("Express app serves health, 404, 401 on protected routes, and blocks disabled admin provisioning when DB is ready", async () => {
  const app = createApp({ isDbReady: () => true });
  const { server, baseUrl } = await startTestServer(app);
  try {
    const healthRes = await fetch(`${baseUrl}/api/health`);
    assert.equal(healthRes.status, 200);
    const healthJson = await healthRes.json();
    assert.equal(healthJson.server, "Running");
    assert.equal(healthJson.service, "ReadyAll API");
    assert.equal(healthJson.database, "Connected");
    assert.equal(healthJson.ready, true);

    const notFoundRes = await fetch(`${baseUrl}/api/nonexistent`);
    assert.equal(notFoundRes.status, 404);

    for (const path of [
      "/api/auth/me",
      "/api/emergency-card",
      "/api/evacuation-plans",
      "/api/contacts",
      "/api/sos",
      "/api/admin/dashboard",
    ]) {
      const protectedRes = await fetch(`${baseUrl}${path}`);
      assert.equal(protectedRes.status, 401, `Expected 401 for ${path}`);
    }

    const badJsonRes = await fetch(`${baseUrl}/api/auth/login`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: "{bad json",
    });
    assert.equal(badJsonRes.status, 400);

    delete process.env.ADMIN_PROVISION_CODE;
    const adminProvRes = await fetch(`${baseUrl}/api/auth/admin/provision`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        fullName: "Attempted Admin",
        email: "x@example.com",
        mobileNumber: "+91 90000 00000",
        password: "StrongPassword1",
        acceptedTerms: true,
        provisioningCode: "guess",
      }),
    });
    assert.equal(adminProvRes.status, 403);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
});

test("Rate limiter enforces 429 and excludes /api/health", () => {
  const limiter = createRateLimiter({ windowMs: 60000, max: 2 });
  const makeRes = () => {
    const headers = {};
    let statusCode = 200;
    let payload = null;
    return {
      headers,
      get statusCode() { return statusCode; },
      get payload() { return payload; },
      setHeader(k, v) { headers[k] = v; },
      status(code) { statusCode = code; return this; },
      json(body) { payload = body; return this; },
    };
  };

  let nextCalls = 0;
  const req = { ip: "203.0.113.10", path: "/login", originalUrl: "/api/auth/login" };
  limiter(req, makeRes(), () => nextCalls++);
  limiter(req, makeRes(), () => nextCalls++);
  const blockedRes = makeRes();
  limiter(req, blockedRes, () => nextCalls++);
  assert.equal(nextCalls, 2);
  assert.equal(blockedRes.statusCode, 429);
  assert.ok(blockedRes.headers["Retry-After"]);

  let healthNext = false;
  limiter({ ip: "203.0.113.10", path: "/health", originalUrl: "/api/health" }, makeRes(), () => {
    healthNext = true;
  });
  assert.equal(healthNext, true);
});
