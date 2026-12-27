const AuditLog = require("../models/AuditLog");

/**
 * Records non-sensitive application activity metadata.
 * NEVER pass passwords, JWTs, secrets, or raw medical text in `note`.
 */
async function recordAudit({
  eventType,
  actorId,
  targetId = null,
  succeeded = true,
  note = "",
}) {
  try {
    await AuditLog.create({
      eventType,
      actorId: String(actorId || "anonymous"),
      targetId: targetId ? String(targetId) : null,
      succeeded: Boolean(succeeded),
      note: String(note || "").slice(0, 240),
    });
  } catch {
    // Non-fatal: audit logging should not crash user requests when DB is unavailable in tests.
  }
}

module.exports = { recordAudit };
