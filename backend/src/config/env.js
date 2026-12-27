const env = {
  get port() {
    return Number(process.env.PORT) || 3000;
  },
  get nodeEnv() {
    return process.env.NODE_ENV || "development";
  },
  get mongoUri() {
    return process.env.MONGO_URI || "";
  },
  get jwtSecret() {
    return process.env.JWT_SECRET || "";
  },
  get jwtExpiresIn() {
    return process.env.JWT_EXPIRES_IN || "7d";
  },
  get adminProvisionCode() {
    return (process.env.ADMIN_PROVISION_CODE || "").trim();
  },
  get corsOrigins() {
    const raw = (process.env.CORS_ORIGINS || "").trim();
    if (!raw) return [];
    return raw
      .split(",")
      .map((s) => s.trim())
      .filter(Boolean);
  },
};

function validateRuntimeEnv() {
  const missing = [];
  if (!env.mongoUri) missing.push("MONGO_URI");
  if (!env.jwtSecret || env.jwtSecret.length < 16) {
    missing.push("JWT_SECRET (minimum 16 characters; 32+ recommended)");
  }
  return missing;
}

module.exports = { env, validateRuntimeEnv };
