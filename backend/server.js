
require("dotenv").config();

const { env, validateRuntimeEnv } = require("./src/config/env");
const { connectDatabase, disconnectDatabase } = require("./src/config/db");
const { createApp } = require("./src/app");

async function startServer() {
  const missingEnv = validateRuntimeEnv();
  if (missingEnv.length > 0) {
    console.error(
      `Missing required environment variables (check backend/.env locally or Render Environment settings): ${missingEnv.join(", ")}`
    );
    process.exit(1);
  }

  try {
    await connectDatabase();
    console.log("MongoDB connected successfully!");

    const app = createApp();
    const server = app.listen(env.port, "0.0.0.0", () => {
      console.log(`ReadyAll Backend running on port ${env.port}`);
    });

    const shutdown = async () => {
      server.close(async () => {
        await disconnectDatabase();
        process.exit(0);
      });
    };
    process.on("SIGINT", shutdown);
    process.on("SIGTERM", shutdown);
  } catch (error) {
    console.error("MongoDB connection failed:", error.message);
    process.exit(1);
  }
}

startServer();
