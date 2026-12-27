const mongoose = require("mongoose");
const { env } = require("./env");

async function connectDatabase(uri = env.mongoUri) {
  if (!uri) {
    throw new Error("MONGO_URI is not configured in environment.");
  }
  await mongoose.connect(uri);
  return mongoose.connection;
}

async function disconnectDatabase() {
  if (mongoose.connection.readyState !== 0) {
    await mongoose.disconnect();
  }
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

module.exports = { connectDatabase, disconnectDatabase, getDatabaseStatus };
