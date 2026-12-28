const express = require("express");
const { getDatabaseStatus, isDatabaseConnected } = require("../config/db");
const { createRequireDatabase } = require("../middleware/requireDatabase");
const authRoutes = require("./authRoutes");
const emergencyCardRoutes = require("./emergencyCardRoutes");
const evacuationRoutes = require("./evacuationRoutes");
const contactRoutes = require("./contactRoutes");
const sosRoutes = require("./sosRoutes");
const adminRoutes = require("./adminRoutes");

function createApiRouter({ isDbReady = isDatabaseConnected } = {}) {
  const router = express.Router();

  router.get("/health", (req, res) => {
    const ready = Boolean(isDbReady());
    const database = ready ? "Connected" : getDatabaseStatus();
    res.status(ready ? 200 : 503).json({
      success: ready,
      server: "Running",
      service: "ReadyAll API",
      database,
      ready,
      timestamp: new Date().toISOString(),
    });
  });

  // Guard all auth & data routes when MongoDB is unavailable.
  const requireDatabase = createRequireDatabase(isDbReady);
  router.use(requireDatabase);

  router.use("/auth", authRoutes);
  router.use("/emergency-card", emergencyCardRoutes);
  router.use("/evacuation-plans", evacuationRoutes);
  router.use("/contacts", contactRoutes);
  router.use("/sos", sosRoutes);
  router.use("/admin", adminRoutes);

  return router;
}

const defaultRouter = createApiRouter();
defaultRouter.createApiRouter = createApiRouter;
module.exports = defaultRouter;
