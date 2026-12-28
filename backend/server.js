require("dotenv").config();

const { env, validateRuntimeEnv } = require("./src/config/env");
const {
  connectDatabaseWithRetry,
  disconnectDatabase,
  isDatabaseConnected,
} = require("./src/config/db");
const { createApp } = require("./src/app");

async function startServer() {
  const missingEnv = validateRuntimeEnv();
  if (missingEnv.length > 0) {
    console.error(
      `Missing required environment variables (check backend/.env locally or Render Environment settings): ${missingEnv.join(", ")}`
    );
    process.exit(1);
  }

  const app = createApp();
  const server = app.listen(env.port, "0.0.0.0", () => {
    console.log(`ReadyAll Backend running on port ${env.port} (0.0.0.0)`);
  });

  server.on("error", (error) => {
    if (error.code === "EADDRINUSE") {
      console.error(`Port ${env.port} is already in use. Stop the other process or change PORT in backend/.env.`);
    } else {
      console.error("Server startup error:", error.message);
    }
    process.exit(1);
  });

  let reconnectTimer = null;
  const connectLoop = async () => {
    if (isDatabaseConnected()) return;
    try {
      await connectDatabaseWithRetry({
        retries: 1,
        delayMs: 3000,
        serverSelectionTimeoutMS: 8000,
      });
    } catch {
      console.error(
        "Database unavailable — /api/health reports 503 and auth routes return 503 until MongoDB connects. Retrying in 30s..."
      );
      reconnectTimer = setTimeout(connectLoop, 30000);
      if (typeof reconnectTimer.unref === "function") {
        reconnectTimer.unref();
      }
    }
  };

  connectLoop();

  const shutdown = async () => {
    if (reconnectTimer) clearTimeout(reconnectTimer);
    server.close(async () => {
      await disconnectDatabase();
      process.exit(0);
    });
  };
  process.on("SIGINT", shutdown);
  process.on("SIGTERM", shutdown);
}

startServer();
