const express = require("express");
const authController = require("../controllers/authController");
const { authenticate } = require("../middleware/auth");

const router = express.Router();

// Public auth routes
router.post("/register", authController.register);
router.post("/login", authController.login);
router.post("/admin/login", authController.adminLogin);
// Protected by external ADMIN_PROVISION_CODE (disabled if unset)
router.post("/admin/provision", authController.provisionAdmin);

// Authenticated profile routes
router.get("/me", authenticate, authController.getMe);
router.patch("/me", authenticate, authController.updateProfile);
router.post("/change-password", authenticate, authController.changePassword);

module.exports = router;
