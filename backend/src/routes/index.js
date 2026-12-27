const express = require("express");
const { getDatabaseStatus } = require("../config/db");
const authRoutes = require("./authRoutes");
const emergencyCardRoutes = require("./emergencyCardRoutes");
const evacuationRoutes = require("./evacuationRoutes");
const contactRoutes = require("./contactRoutes");
const sosRoutes = require("./sosRoutes");
const adminRoutes = require("./adminRoutes");

const router = express.Router();

router.get("/health", (req, res) => {
  const database = getDatabaseStatus();
  const isHealthy = database === "Connected";
  res.status(isHealthy ? 200 : 503).json({
    success: isHealthy,
    service: "ReadyAll API",
    database,
    timestamp: new Date().toISOString(),
  });
});

router.use("/auth", authRoutes);
router.use("/emergency-card", emergencyCardRoutes);
router.use("/evacuation-plans", evacuationRoutes);
router.use("/contacts", contactRoutes);
router.use("/sos", sosRoutes);
router.use("/admin", adminRoutes);

module.exports = router;
