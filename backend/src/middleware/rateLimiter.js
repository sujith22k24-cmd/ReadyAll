/**
 * Lightweight, zero-dependency in-memory rate limiter for Express.
 * Works cleanly behind Render's proxy when `app.set("trust proxy", 1)` is enabled.
 */
function createRateLimiter({
  windowMs = 60 * 1000,
  max = 120,
  message = "Too many requests. Please wait a moment and try again.",
} = {}) {
  const buckets = new Map();

  // Periodic cleanup to prevent unbounded memory growth
  const cleanupTimer = setInterval(() => {
    const now = Date.now();
    for (const [key, entry] of buckets.entries()) {
      if (now >= entry.resetAt) {
        buckets.delete(key);
      }
    }
  }, Math.max(windowMs, 60 * 1000));
  if (typeof cleanupTimer.unref === "function") {
    cleanupTimer.unref();
  }

  return function rateLimitMiddleware(req, res, next) {
    // Allow Render health checks to never be throttled
    if (req.path === "/health" || req.originalUrl === "/api/health") {
      return next();
    }

    const now = Date.now();
    const key = req.ip || req.socket?.remoteAddress || "unknown";
    let entry = buckets.get(key);

    if (!entry || now >= entry.resetAt) {
      entry = { count: 0, resetAt: now + windowMs };
      buckets.set(key, entry);
    }

    entry.count += 1;
    res.setHeader("X-RateLimit-Limit", String(max));
    res.setHeader("X-RateLimit-Remaining", String(Math.max(0, max - entry.count)));

    if (entry.count > max) {
      const retryAfterSec = Math.max(1, Math.ceil((entry.resetAt - now) / 1000));
      res.setHeader("Retry-After", String(retryAfterSec));
      return res.status(429).json({
        success: false,
        message,
        retryAfterSeconds: retryAfterSec,
      });
    }

    return next();
  };
}

module.exports = { createRateLimiter };
