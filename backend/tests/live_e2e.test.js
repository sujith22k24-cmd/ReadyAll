/**
 * Live MongoDB Atlas + Express API end-to-end test suite for ReadyAll.
 *
 * - Uses ONLY synthetic throwaway accounts tagged with a unique timestamp.
 * - Cleans up ALL created records (users, cards, plans, contacts, shares,
 *   SOS requests, and audit logs tied to test actors) in a finally block.
 * - NEVER prints MONGO_URI, JWT_SECRET, passwords, or tokens.
 * - NEVER contacts real emergency services or sends real messages.
 *
 * Run: node --test tests/live_e2e.test.js
 */
const test = require("node:test");
const assert = require("node:assert/strict");
const http = require("node:http");
const crypto = require("node:crypto");

require("dotenv").config();

const { connectDatabase, disconnectDatabase } = require("../src/config/db");
const { createApp } = require("../src/app");
const User = require("../src/models/User");
const EmergencyCard = require("../src/models/EmergencyCard");
const EvacuationPlan = require("../src/models/EvacuationPlan");
const TrustedContact = require("../src/models/TrustedContact");
const ShareRecord = require("../src/models/ShareRecord");
const SosRequest = require("../src/models/SosRequest");
const AuditLog = require("../src/models/AuditLog");

function startServer(app) {
  return new Promise((resolve) => {
    const server = http.createServer(app);
    server.listen(0, "127.0.0.1", () => {
      const addr = server.address();
      resolve({ server, baseUrl: `http://127.0.0.1:${addr.port}` });
    });
  });
}

async function api(baseUrl, method, path, { token, body } = {}) {
  const headers = { Accept: "application/json" };
  if (body !== undefined) headers["Content-Type"] = "application/json";
  if (token) headers.Authorization = `Bearer ${token}`;
  const res = await fetch(`${baseUrl}${path}`, {
    method,
    headers,
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });
  const text = await res.text();
  let json = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    json = { raw: text };
  }
  return { status: res.status, json };
}

test("Live MongoDB Atlas end-to-end API suite (all 7 modules + RBAC + cleanup)", async (t) => {
  assert.ok(process.env.MONGO_URI, "MONGO_URI must be set in backend/.env");
  assert.ok(process.env.JWT_SECRET && process.env.JWT_SECRET.length >= 16, "JWT_SECRET must be set");

  const stamp = `${Date.now()}-${crypto.randomBytes(3).toString("hex")}`;
  const userAEmail = `e2e-user-a-${stamp}@readyall.test`;
  const userBEmail = `e2e-user-b-${stamp}@readyall.test`;
  const adminEmail = `e2e-admin-${stamp}@readyall.test`;
  const password = `TestPass!${crypto.randomBytes(4).toString("hex")}A1`;
  const newPassword = `NewPass!${crypto.randomBytes(4).toString("hex")}B2`;
  const tempProvisionCode = `PROV-${crypto.randomBytes(12).toString("hex")}`;

  // Temporarily set provisioning code for this test process ONLY (never written to disk)
  const originalProvisionCode = process.env.ADMIN_PROVISION_CODE;
  process.env.ADMIN_PROVISION_CODE = tempProvisionCode;

  const createdUserIds = [];
  const createdEmails = [userAEmail, userBEmail, adminEmail];
  let server = null;
  let baseUrl = "";
  const testStartTime = new Date();

  await connectDatabase();
  const app = createApp();
  ({ server, baseUrl } = await startServer(app));

  try {
    let tokenA = "";
    let userAId = "";
    let tokenB = "";
    let userBId = "";
    let adminToken = "";
    let adminId = "";
    let contactAId = "";
    let shareAId = "";
    let sosAId = "";
    let stepHomeId = "";
    let goBagHomeId = "";

    await t.test("HEALTH-01: /api/health reports Connected", async () => {
      const r = await api(baseUrl, "GET", "/api/health");
      assert.equal(r.status, 200);
      assert.equal(r.json.success, true);
      assert.equal(r.json.database, "Connected");
    });

    await t.test("AUTH-01: Register User A (valid) -> 201, role=user, no passwordHash leak", async () => {
      const r = await api(baseUrl, "POST", "/api/auth/register", {
        body: {
          fullName: "E2E Test User A",
          email: userAEmail,
          mobileNumber: "+91 90000 11111",
          password,
          acceptedTerms: true,
          role: "admin", // Attempted privilege escalation MUST be ignored
        },
      });
      assert.equal(r.status, 201);
      assert.equal(r.json.user.role, "user");
      assert.equal(r.json.user.passwordHash, undefined);
      assert.ok(r.json.token);
      tokenA = r.json.token;
      userAId = r.json.user.id;
      createdUserIds.push(userAId);

      // Verify MongoDB stores hashed password, never plaintext
      const dbUser = await User.findById(userAId).select("+passwordHash");
      assert.ok(dbUser);
      assert.notEqual(dbUser.passwordHash, password);
      assert.ok(dbUser.passwordHash.startsWith("$2"));
    });

    await t.test("AUTH-02: Duplicate email registration -> 409", async () => {
      const r = await api(baseUrl, "POST", "/api/auth/register", {
        body: {
          fullName: "Duplicate",
          email: userAEmail.toUpperCase(),
          mobileNumber: "+91 90000 11111",
          password,
          acceptedTerms: true,
        },
      });
      assert.equal(r.status, 409);
    });

    await t.test("AUTH-03: Weak password & missing terms -> 400", async () => {
      const r1 = await api(baseUrl, "POST", "/api/auth/register", {
        body: {
          fullName: "Weak",
          email: `weak-${stamp}@readyall.test`,
          mobileNumber: "+91 90000 11112",
          password: "weak",
          acceptedTerms: true,
        },
      });
      assert.equal(r1.status, 400);

      const r2 = await api(baseUrl, "POST", "/api/auth/register", {
        body: {
          fullName: "No Terms",
          email: `noterms-${stamp}@readyall.test`,
          mobileNumber: "+91 90000 11113",
          password,
          acceptedTerms: false,
        },
      });
      assert.equal(r2.status, 400);
    });

    await t.test("AUTH-04: Login valid/invalid & /api/auth/me", async () => {
      const bad = await api(baseUrl, "POST", "/api/auth/login", {
        body: { email: userAEmail, password: "WrongPassword123" },
      });
      assert.equal(bad.status, 401);

      const ok = await api(baseUrl, "POST", "/api/auth/login", {
        body: { email: userAEmail, password },
      });
      assert.equal(ok.status, 200);
      tokenA = ok.json.token;

      const me = await api(baseUrl, "GET", "/api/auth/me", { token: tokenA });
      assert.equal(me.status, 200);
      assert.equal(me.json.user.email, userAEmail);
      assert.equal(me.json.user.passwordHash, undefined);

      const badToken = await api(baseUrl, "GET", "/api/auth/me", { token: "invalid.jwt.token" });
      assert.equal(badToken.status, 401);
    });

    await t.test("AUTH-05: Profile update & password change", async () => {
      const upd = await api(baseUrl, "PATCH", "/api/auth/me", {
        token: tokenA,
        body: { preferredLanguage: "Tamil", homeAddress: "12 Demo Street" },
      });
      assert.equal(upd.status, 200);
      assert.equal(upd.json.user.preferredLanguage, "Tamil");

      const wrongPwd = await api(baseUrl, "POST", "/api/auth/change-password", {
        token: tokenA,
        body: { currentPassword: "WrongPassword123", newPassword },
      });
      assert.equal(wrongPwd.status, 401);

      const okPwd = await api(baseUrl, "POST", "/api/auth/change-password", {
        token: tokenA,
        body: { currentPassword: password, newPassword },
      });
      assert.equal(okPwd.status, 200);

      const loginNew = await api(baseUrl, "POST", "/api/auth/login", {
        body: { email: userAEmail, password: newPassword },
      });
      assert.equal(loginNew.status, 200);
      tokenA = loginNew.json.token;
    });

    await t.test("AUTH-06: Register User B for cross-user isolation tests", async () => {
      const r = await api(baseUrl, "POST", "/api/auth/register", {
        body: {
          fullName: "E2E Test User B",
          email: userBEmail,
          mobileNumber: "+91 90000 22222",
          password,
          acceptedTerms: true,
        },
      });
      assert.equal(r.status, 201);
      tokenB = r.json.token;
      userBId = r.json.user.id;
      createdUserIds.push(userBId);
    });

    await t.test("CARD-01: Update & retrieve Emergency Card + readiness calculation", async () => {
      const rEmpty = await api(baseUrl, "GET", "/api/emergency-card/readiness", { token: tokenA });
      assert.equal(rEmpty.status, 200);
      assert.equal(rEmpty.json.readiness.completedSections, 1); // profile initialized with fullName

      const put = await api(baseUrl, "PUT", "/api/emergency-card", {
        token: tokenA,
        body: {
          profile: { bloodType: "O+", criticalAlert: "Uses manual wheelchair" },
          mobility: { mobilityAids: "Manual wheelchair", stairOrLiftConstraints: "No stairs" },
          medical: { allergies: "Penicillin (test)", conditions: "Asthma (test)" },
          communication: { preferredMethods: "Text messages" },
        },
      });
      assert.equal(put.status, 200);
      assert.equal(put.json.card.medical.allergies, "Penicillin (test)");

      const getB = await api(baseUrl, "GET", "/api/emergency-card", { token: tokenB });
      assert.equal(getB.status, 200);
      assert.equal(getB.json.card.medical.allergies, ""); // User B CANNOT see User A's card
    });

    await t.test("EVAC-01: Home & Workplace plans CRUD + steps CRUD + go-bag CRUD", async () => {
      const badType = await api(baseUrl, "PUT", "/api/evacuation-plans/invalid", {
        token: tokenA,
        body: { locationName: "Bad" },
      });
      assert.equal(badType.status, 400);

      const home = await api(baseUrl, "PUT", "/api/evacuation-plans/home", {
        token: tokenA,
        body: {
          locationName: "Test Home",
          primaryExit: "North ramp",
          assemblyPoint: "Gate A",
          markReviewed: true,
        },
      });
      assert.equal(home.status, 200);
      assert.ok(home.json.plan.lastReviewedAt);

      const work = await api(baseUrl, "PUT", "/api/evacuation-plans/workplace", {
        token: tokenA,
        body: { locationName: "Test Office", primaryExit: "East accessible exit" },
      });
      assert.equal(work.status, 200);

      const addStep = await api(baseUrl, "POST", "/api/evacuation-plans/home/steps", {
        token: tokenA,
        body: { title: "Grab go-bag", details: "By front door" },
      });
      assert.equal(addStep.status, 201);
      stepHomeId = addStep.json.plan.steps[0].id;

      const updStep = await api(baseUrl, "PATCH", `/api/evacuation-plans/home/steps/${stepHomeId}`, {
        token: tokenA,
        body: { isCompleted: true },
      });
      assert.equal(updStep.status, 200);
      assert.equal(updStep.json.plan.steps[0].isCompleted, true);

      const addBag = await api(baseUrl, "POST", "/api/evacuation-plans/home/go-bag", {
        token: tokenA,
        body: { label: "Spare charger", category: "Mobility" },
      });
      assert.equal(addBag.status, 201);
      goBagHomeId = addBag.json.plan.goBagItems[0].id;

      const updBag = await api(baseUrl, "PATCH", `/api/evacuation-plans/home/go-bag/${goBagHomeId}`, {
        token: tokenA,
        body: { isPacked: true },
      });
      assert.equal(updBag.status, 200);
      assert.equal(updBag.json.plan.goBagItems[0].isPacked, true);

      // Cross-user isolation
      const listB = await api(baseUrl, "GET", "/api/evacuation-plans", { token: tokenB });
      assert.equal(listB.json.plans.length, 0);

      const delStep = await api(baseUrl, "DELETE", `/api/evacuation-plans/home/steps/${stepHomeId}`, {
        token: tokenA,
      });
      assert.equal(delStep.status, 200);
      assert.equal(delStep.json.plan.steps.length, 0);

      const delBag = await api(baseUrl, "DELETE", `/api/evacuation-plans/home/go-bag/${goBagHomeId}`, {
        token: tokenA,
      });
      assert.equal(delBag.status, 200);
      assert.equal(delBag.json.plan.goBagItems.length, 0);
    });

    await t.test("CONTACT-01: Contact CRUD, validation, consent gating, privacy filtering, revoke", async () => {
      const badPhone = await api(baseUrl, "POST", "/api/contacts", {
        token: tokenA,
        body: { name: "Bad", phone: "12" },
      });
      assert.equal(badPhone.status, 400);

      const create = await api(baseUrl, "POST", "/api/contacts", {
        token: tokenA,
        body: {
          name: "Test Neighbour",
          role: "neighbour",
          phone: "+91 90000 33333",
          shareMobility: true,
          shareMedical: false, // Must filter out allergies/bloodType/conditions
          shareCommunication: true,
          shareEvacuation: true,
        },
      });
      assert.equal(create.status, 201);
      contactAId = create.json.contact.id;

      // User B CANNOT edit or delete User A's contact
      const bTry = await api(baseUrl, "DELETE", `/api/contacts/${contactAId}`, { token: tokenB });
      assert.equal(bTry.status, 404);

      const preview = await api(baseUrl, "GET", `/api/contacts/${contactAId}/share-preview`, {
        token: tokenA,
      });
      assert.equal(preview.status, 200);
      assert.equal(preview.json.includedFields.includes("medical"), false);
      assert.doesNotMatch(preview.json.summaryText, /Penicillin/);

      const noConsent = await api(baseUrl, "POST", `/api/contacts/${contactAId}/share`, {
        token: tokenA,
        body: { consentConfirmed: false },
      });
      assert.equal(noConsent.status, 400);

      const shared = await api(baseUrl, "POST", `/api/contacts/${contactAId}/share`, {
        token: tokenA,
        body: { consentConfirmed: true },
      });
      assert.equal(shared.status, 201);
      shareAId = shared.json.share.id;
      assert.equal(shared.json.share.status, "active");

      const revoked = await api(baseUrl, "PATCH", `/api/contacts/shares/${shareAId}/revoke`, {
        token: tokenA,
      });
      assert.equal(revoked.status, 200);
      assert.equal(revoked.json.share.status, "revoked");
    });

    await t.test("READINESS-01: Full readiness reaches 100% (7/7)", async () => {
      const r = await api(baseUrl, "GET", "/api/emergency-card/readiness", { token: tokenA });
      assert.equal(r.status, 200);
      assert.equal(r.json.readiness.completedSections, 7);
      assert.equal(r.json.readiness.percentage, 100);
    });

    await t.test("SOS-01: Consent required, create/list/update, cross-user blocked", async () => {
      const noConsent = await api(baseUrl, "POST", "/api/sos", {
        token: tokenA,
        body: { description: "Help test", consentConfirmed: false },
      });
      assert.equal(noConsent.status, 400);

      const idempKey = `sos-e2e-${stamp}`;
      const created = await api(baseUrl, "POST", "/api/sos", {
        token: tokenA,
        body: {
          description: "Synthetic SOS verification test",
          assistanceNeeds: ["Wheelchair transfer"],
          contactIds: [contactAId],
          consentConfirmed: true,
          clientRequestId: idempKey,
        },
      });
      assert.equal(created.status, 201);
      assert.equal(created.json.sos.status, "pending");
      sosAId = created.json.sos.id;

      // Retrying with the same clientRequestId must NOT create a duplicate SOS
      const retry = await api(baseUrl, "POST", "/api/sos", {
        token: tokenA,
        body: {
          description: "Synthetic SOS verification test",
          assistanceNeeds: ["Wheelchair transfer"],
          contactIds: [contactAId],
          consentConfirmed: true,
          clientRequestId: idempKey,
        },
      });
      assert.equal(retry.status, 200);
      assert.equal(retry.json.duplicate, true);
      assert.equal(retry.json.sos.id, sosAId);

      const bUpdate = await api(baseUrl, "PATCH", `/api/sos/${sosAId}/status`, {
        token: tokenB,
        body: { status: "cancelled" },
      });
      assert.equal(bUpdate.status, 404);

      const badStatus = await api(baseUrl, "PATCH", `/api/sos/${sosAId}/status`, {
        token: tokenA,
        body: { status: "acknowledged" }, // Users cannot self-acknowledge
      });
      assert.equal(badStatus.status, 400);
    });

    await t.test("ADMIN-01: User blocked from admin routes & admin login; provisioning requires valid code", async () => {
      const deniedDash = await api(baseUrl, "GET", "/api/admin/dashboard", { token: tokenA });
      assert.equal(deniedDash.status, 403);

      const deniedAdminLogin = await api(baseUrl, "POST", "/api/auth/admin/login", {
        body: { email: userAEmail, password: newPassword },
      });
      assert.equal(deniedAdminLogin.status, 403);

      const wrongProv = await api(baseUrl, "POST", "/api/auth/admin/provision", {
        body: {
          fullName: "Bad Admin",
          email: adminEmail,
          mobileNumber: "+91 90000 99999",
          password,
          acceptedTerms: true,
          provisioningCode: "WRONG-CODE",
        },
      });
      assert.equal(wrongProv.status, 403);

      const okProv = await api(baseUrl, "POST", "/api/auth/admin/provision", {
        body: {
          fullName: "E2E Test Admin",
          email: adminEmail,
          mobileNumber: "+91 90000 99999",
          password,
          acceptedTerms: true,
          provisioningCode: tempProvisionCode,
        },
      });
      assert.equal(okProv.status, 201);
      adminId = okProv.json.user.id;
      createdUserIds.push(adminId);

      const adminLogin = await api(baseUrl, "POST", "/api/auth/admin/login", {
        body: { email: adminEmail, password },
      });
      assert.equal(adminLogin.status, 200);
      adminToken = adminLogin.json.token;
    });

    await t.test("ADMIN-02: Dashboard stats, user search, deactivate/reactivate, redacted SOS, audit logs", async () => {
      const dash = await api(baseUrl, "GET", "/api/admin/dashboard", { token: adminToken });
      assert.equal(dash.status, 200);
      assert.ok(dash.json.stats.totalUsers >= 3);

      const users = await api(baseUrl, "GET", `/api/admin/users?search=${stamp}`, {
        token: adminToken,
      });
      assert.equal(users.status, 200);
      assert.equal(users.json.users.length, 3);

      // Deactivate User B -> blocks User B's login & existing JWT
      const deact = await api(baseUrl, "PATCH", `/api/admin/users/${userBId}/status`, {
        token: adminToken,
        body: { isActive: false },
      });
      assert.equal(deact.status, 200);
      assert.equal(deact.json.user.isActive, false);

      const bBlocked = await api(baseUrl, "GET", "/api/auth/me", { token: tokenB });
      assert.equal(bBlocked.status, 403);

      // Cannot deactivate self
      const selfDeact = await api(baseUrl, "PATCH", `/api/admin/users/${adminId}/status`, {
        token: adminToken,
        body: { isActive: false },
      });
      assert.equal(selfDeact.status, 400);

      // Redacted SOS view MUST NOT contain description / medical text
      const adminSos = await api(baseUrl, "GET", "/api/admin/sos", { token: adminToken });
      assert.equal(adminSos.status, 200);
      const found = adminSos.json.requests.find((r) => r.id === sosAId);
      assert.ok(found);
      assert.equal(found.description, undefined);

      const ack = await api(baseUrl, "PATCH", `/api/admin/sos/${sosAId}/status`, {
        token: adminToken,
        body: { status: "acknowledged" },
      });
      assert.equal(ack.status, 200);
      assert.equal(ack.json.sos.status, "acknowledged");

      // Audit logs exist & never contain passwords or JWTs
      const logs = await api(baseUrl, "GET", "/api/admin/audit-logs", { token: adminToken });
      assert.equal(logs.status, 200);
      const serialized = JSON.stringify(logs.json.logs);
      assert.equal(serialized.includes(password), false);
      assert.equal(serialized.includes(newPassword), false);
      assert.equal(serialized.includes(tokenA), false);
      assert.equal(serialized.includes("Penicillin"), false);
    });

    await t.test("CLEANUP-CHECK: Delete contact & evacuation plan via API", async () => {
      const delContact = await api(baseUrl, "DELETE", `/api/contacts/${contactAId}`, {
        token: tokenA,
      });
      assert.equal(delContact.status, 200);

      const delPlan = await api(baseUrl, "DELETE", "/api/evacuation-plans/workplace", {
        token: tokenA,
      });
      assert.equal(delPlan.status, 200);
    });
  } finally {
    if (originalProvisionCode === undefined) {
      delete process.env.ADMIN_PROVISION_CODE;
    } else {
      process.env.ADMIN_PROVISION_CODE = originalProvisionCode;
    }

    // Remove all synthetic test records from MongoDB Atlas
    const dbUsers = await User.find({ email: { $in: createdEmails } }).select("_id");
    const ids = [...new Set([...createdUserIds, ...dbUsers.map((u) => String(u._id))])];
    if (ids.length > 0) {
      await Promise.all([
        EmergencyCard.deleteMany({ userId: { $in: ids } }),
        EvacuationPlan.deleteMany({ userId: { $in: ids } }),
        TrustedContact.deleteMany({ userId: { $in: ids } }),
        ShareRecord.deleteMany({ userId: { $in: ids } }),
        SosRequest.deleteMany({ userId: { $in: ids } }),
        AuditLog.deleteMany({
          $or: [
            { actorId: { $in: ids } },
            { targetId: { $in: ids } },
            { createdAt: { $gte: testStartTime }, actorId: { $in: ["anonymous", "unauthenticated", "provisioning-authority"] } },
          ],
        }),
        User.deleteMany({ _id: { $in: ids } }),
      ]);
    }

    if (server) {
      await new Promise((resolve) => server.close(resolve));
    }
    await disconnectDatabase();
  }
});
