const User = require("../models/User");
const SosRequest = require("../models/SosRequest");
const AuditLog = require("../models/AuditLog");
const ShareRecord = require("../models/ShareRecord");
const { ApiError } = require("../middleware/errorHandler");
const { cleanString, assertObjectId } = require("../middleware/validate");
const { recordAudit } = require("../utils/audit");

async function getDashboardStats(req, res) {
  const [totalUsers, activeUsers, adminCount, pendingSos, activeShares, recentLogs] =
    await Promise.all([
      User.countDocuments({}),
      User.countDocuments({ isActive: true }),
      User.countDocuments({ role: "admin", isActive: true }),
      SosRequest.countDocuments({ status: "pending" }),
      ShareRecord.countDocuments({ status: "active" }),
      AuditLog.find({}).sort({ createdAt: -1 }).limit(10),
    ]);

  res.json({
    success: true,
    stats: {
      totalUsers,
      activeUsers,
      adminCount,
      pendingSos,
      activeShares,
    },
    recentActivity: recentLogs.map((l) => l.toClientJSON()),
  });
}

async function listUsers(req, res) {
  const search = cleanString(req.query?.search, 80);
  const roleFilter = cleanString(req.query?.role, 20);
  const filter = {};

  if (roleFilter === "user" || roleFilter === "admin") {
    filter.role = roleFilter;
  }
  if (search) {
    const escaped = search.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    filter.$or = [
      { fullName: { $regex: escaped, $options: "i" } },
      { email: { $regex: escaped, $options: "i" } },
    ];
  }

  const users = await User.find(filter).sort({ createdAt: -1 }).limit(100);
  res.json({
    success: true,
    users: users.map((u) => u.toSafeJSON()),
  });
}

async function updateUserStatus(req, res) {
  const { userId } = req.params;
  assertObjectId(userId, "userId");

  if (typeof req.body?.isActive !== "boolean") {
    throw new ApiError(400, "isActive boolean is required.");
  }

  const target = await User.findById(userId);
  if (!target) throw new ApiError(404, "User not found.");

  if (String(target._id) === String(req.user._id) && req.body.isActive === false) {
    throw new ApiError(400, "You cannot deactivate your own administrator account.");
  }

  if (target.role === "admin" && req.body.isActive === false) {
    const activeAdmins = await User.countDocuments({ role: "admin", isActive: true });
    if (activeAdmins <= 1) {
      throw new ApiError(400, "Cannot deactivate the last active administrator.");
    }
  }

  target.isActive = req.body.isActive;
  await target.save();

  await recordAudit({
    eventType: "account_status_changed",
    actorId: req.user._id,
    targetId: target._id,
    succeeded: true,
    note: `Account set to ${target.isActive ? "active" : "inactive"}.`,
  });

  res.json({ success: true, user: target.toSafeJSON() });
}

async function updateUserRole(req, res) {
  const { userId } = req.params;
  assertObjectId(userId, "userId");

  const nextRole = cleanString(req.body?.role, 20);
  if (nextRole !== "user" && nextRole !== "admin") {
    throw new ApiError(400, "role must be 'user' or 'admin'.");
  }

  const target = await User.findById(userId);
  if (!target) throw new ApiError(404, "User not found.");

  if (target.role === "admin" && nextRole !== "admin") {
    const activeAdmins = await User.countDocuments({ role: "admin", isActive: true });
    if (activeAdmins <= 1) {
      throw new ApiError(400, "Cannot demote the last active administrator.");
    }
  }

  target.role = nextRole;
  await target.save();

  await recordAudit({
    eventType: "role_changed",
    actorId: req.user._id,
    targetId: target._id,
    succeeded: true,
    note: `Role updated to ${nextRole}.`,
  });

  res.json({ success: true, user: target.toSafeJSON() });
}

async function listSosRequests(req, res) {
  const statusFilter = cleanString(req.query?.status, 30);
  const filter = {};
  if (["pending", "acknowledged", "resolved", "cancelled"].includes(statusFilter)) {
    filter.status = statusFilter;
  }
  const rows = await SosRequest.find(filter).sort({ createdAt: -1 }).limit(100);
  res.json({
    success: true,
    requests: rows.map((r) => r.toAdminJSON()),
  });
}

async function acknowledgeSos(req, res) {
  const { sosId } = req.params;
  assertObjectId(sosId, "sosId");

  const nextStatus = cleanString(req.body?.status, 30);
  if (!["acknowledged", "resolved", "cancelled"].includes(nextStatus)) {
    throw new ApiError(400, "Invalid admin SOS status.");
  }

  const sos = await SosRequest.findByIdAndUpdate(
    sosId,
    { status: nextStatus },
    { returnDocument: "after" }
  );
  if (!sos) throw new ApiError(404, "SOS request not found.");

  await recordAudit({
    eventType: "sos_updated",
    actorId: req.user._id,
    targetId: sos._id,
    succeeded: true,
    note: `Admin updated SOS status to ${nextStatus}.`,
  });

  res.json({ success: true, sos: sos.toAdminJSON() });
}

async function listAuditLogs(req, res) {
  const eventType = cleanString(req.query?.eventType, 50);
  const filter = eventType ? { eventType } : {};
  const logs = await AuditLog.find(filter).sort({ createdAt: -1 }).limit(150);
  res.json({
    success: true,
    logs: logs.map((l) => l.toClientJSON()),
  });
}

module.exports = {
  getDashboardStats,
  listUsers,
  updateUserStatus,
  updateUserRole,
  listSosRequests,
  acknowledgeSos,
  listAuditLogs,
};
