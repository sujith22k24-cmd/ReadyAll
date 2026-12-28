const mongoose = require("mongoose");
const { env } = require("./env");

async function connectDatabase(
  uri = env.mongoUri,
  { serverSelectionTimeoutMS = 8000 } = {}
) {
  if (!uri) {
    throw new Error("MONGO_URI is not configured in environment.");
  }
  await mongoose.connect(uri, {
    serverSelectionTimeoutMS,
  });
  return mongoose.connection;
}

/**
 * Attempts to connect to MongoDB Atlas with bounded retries.
 * Never logs connection URIs or credentials.
 */
async function connectDatabaseWithRetry({
  uri = env.mongoUri,
  retries = 2,
  delayMs = 3000,
  serverSelectionTimeoutMS = 8000,
  logger = console,
} = {}) {
  let lastError = null;
  for (let attempt = 1; attempt <= retries + 1; attempt++) {
    try {
      const conn = await connectDatabase(uri, { serverSelectionTimeoutMS });
      logger.log("MongoDB connected successfully!");
      return conn;
    } catch (error) {
      lastError = error;
      logger.error(
        `MongoDB connection attempt ${attempt}/${retries + 1} failed (${error.name}): ${error.message}`
      );
      if (error.name === "MongooseServerSelectionError") {
        logger.error(
          "Hint: Verify your current public IP is allowed in MongoDB Atlas -> Network Access and that the cluster is not paused."
        );
      }
      if (attempt <= retries) {
        await new Promise((resolve) => setTimeout(resolve, delayMs));
      }
    }
  }
  throw lastError;
}

async function disconnectDatabase() {
  if (mongoose.connection.readyState !== 0) {
    await mongoose.disconnect();
  }
}

function isDatabaseConnected() {
  return mongoose.connection.readyState === 1;
}

function getDatabaseStatus() {
  const states = {
    0: "Disconnected",
    1: "Connected",
    2: "Connecting",
    3: "Disconnecting",
  };
  return states[mongoose.connection.readyState] || "Unknown";
}

module.exports = {
  connectDatabase,
  connectDatabaseWithRetry,
  disconnectDatabase,
  isDatabaseConnected,
  getDatabaseStatus,
};
