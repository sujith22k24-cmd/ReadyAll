const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const { env } = require("./config/env");
const { createApiRouter } = require("./routes");
const { createRateLimiter } = require("./middleware/rateLimiter");
const { notFoundHandler, errorHandler } = require("./middleware/errorHandler");

function createApp({ isDbReady } = {}) {
  const app = express();

  // Required behind Render's reverse proxy so req.ip reflects the real client IP
  app.set("trust proxy", 1);

  app.use(helmet());
  const origins = env.corsOrigins;
  app.use(
    cors(
      origins.length > 0
        ? {
            origin: origins,
            credentials: false,
          }
        : undefined
    )
  );
  app.use(express.json({ limit: "1mb" }));

  // General API rate limit (health check excluded)
  app.use(
    "/api",
    createRateLimiter({
      windowMs: 60 * 1000,
      max: 180,
      message: "Too many API requests. Please wait a minute and try again.",
    })
  );

  // Stricter rate limit on authentication endpoints
  app.use(
    "/api/auth",
    createRateLimiter({
      windowMs: 15 * 60 * 1000,
      max: 30,
      message: "Too many authentication attempts. Please try again later.",
    })
  );

  app.get("/", (req, res) => {
    res.json({
      success: true,
      message: "ReadyAll Backend is running!",
      version: "1.0.0",
    });
  });

  app.use("/api", createApiRouter(isDbReady ? { isDbReady } : undefined));

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}

module.exports = { createApp };
