const jwt = require("jsonwebtoken");
const User = require("../models/User");
const { env } = require("../config/env");
const { ApiError } = require("./errorHandler");
const { recordAudit } = require("../utils/audit");

function signAccessToken(user) {
  if (!env.jwtSecret) {
    throw new ApiError(
      500,
      "JWT_SECRET is not configured on the server. Add it to backend/.env."
    );
  }
  return jwt.sign(
    {
      sub: String(user._id),
      role: user.role,
    },
    env.jwtSecret,
    { expiresIn: env.jwtExpiresIn }
  );
}

async function authenticate(req, res, next) {
  const header = req.headers.authorization || "";
  if (!header.startsWith("Bearer ")) {
    return next(new ApiError(401, "Authentication token is required."));
  }
  const token = header.slice(7).trim();
  if (!token) {
    return next(new ApiError(401, "Authentication token is empty."));
  }
  if (!env.jwtSecret) {
    return next(
      new ApiError(500, "Server authentication is not configured (missing JWT_SECRET).")
    );
  }

  let payload;
  try {
    payload = jwt.verify(token, env.jwtSecret);
  } catch {
    return next(new ApiError(401, "Invalid or expired authentication token."));
  }

  const user = await User.findById(payload.sub);
  if (!user) {
    return next(new ApiError(401, "Account associated with this token no longer exists."));
  }
  if (!user.isActive) {
    return next(new ApiError(403, "Account is deactivated. Contact an administrator."));
  }

  req.user = user;
  return next();
}

function requireRole(...allowedRoles) {
  return async (req, res, next) => {
    if (!req.user) {
      return next(new ApiError(401, "Authentication required."));
    }
    if (!allowedRoles.includes(req.user.role)) {
      await recordAudit({
        eventType: "unauthorized_access",
        actorId: String(req.user._id),
        succeeded: false,
        note: `Blocked ${req.user.role} from ${req.method} ${req.originalUrl}`,
      });
      return next(
        new ApiError(403, "You do not have permission to perform this action.")
      );
    }
    return next();
  };
}

module.exports = { signAccessToken, authenticate, requireRole };
