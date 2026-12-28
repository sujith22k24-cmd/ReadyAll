const { isDatabaseConnected } = require("../config/db");

/**
 * Prevents auth and data endpoints from hanging or pretending to succeed
 * when MongoDB is disconnected.
 */
function createRequireDatabase(checkFn = isDatabaseConnected) {
  return function requireDatabase(req, res, next) {
    if (!checkFn()) {
      return res.status(503).json({
        success: false,
        message:
          "Database is currently unavailable. Please verify MongoDB Atlas connectivity and try again shortly.",
      });
    }
    return next();
  };
}

module.exports = { createRequireDatabase };
