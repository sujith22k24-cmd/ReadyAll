const express = require("express");
const adminController = require("../controllers/adminController");
const { authenticate, requireRole } = require("../middleware/auth");

const router = express.Router();

// Strict authentication + backend role-based authorization on all admin endpoints.
router.use(authenticate, requireRole("admin"));

router.get("/dashboard", adminController.getDashboardStats);
router.get("/users", adminController.listUsers);
router.patch("/users/:userId/status", adminController.updateUserStatus);
router.patch("/users/:userId/role", adminController.updateUserRole);
router.get("/sos", adminController.listSosRequests);
router.patch("/sos/:sosId/status", adminController.acknowledgeSos);
router.get("/audit-logs", adminController.listAuditLogs);

module.exports = router;
