const crypto = require("crypto");
const bcrypt = require("bcryptjs");
const User = require("../models/User");
const EmergencyCard = require("../models/EmergencyCard");
const { env } = require("../config/env");
const { ApiError } = require("../middleware/errorHandler");
const { signAccessToken } = require("../middleware/auth");
const {
  cleanString,
  isValidEmail,
  isValidPhone,
  validatePasswordStrength,
} = require("../middleware/validate");
const { recordAudit } = require("../utils/audit");

const SALT_ROUNDS = 10;

function timingSafeMatch(input, expected) {
  const a = Buffer.from(String(input || ""), "utf8");
  const b = Buffer.from(String(expected || ""), "utf8");
  if (a.length === 0 || a.length !== b.length) return false;
  return crypto.timingSafeEqual(a, b);
}

function validateRegistrationBody(body) {
  const fullName = cleanString(body?.fullName, 80);
  const email = cleanString(body?.email, 120).toLowerCase();
  const mobileNumber = cleanString(body?.mobileNumber, 20);
  const password = typeof body?.password === "string" ? body.password : "";
  const acceptedTerms = Boolean(body?.acceptedTerms);

  if (fullName.length < 2) {
    throw new ApiError(400, "Full name must be at least 2 characters.");
  }
  if (!isValidEmail(email)) {
    throw new ApiError(400, "Enter a valid email address.");
  }
  if (!isValidPhone(mobileNumber)) {
    throw new ApiError(400, "Enter a valid mobile number (7 to 15 digits).");
  }
  const pwdError = validatePasswordStrength(password);
  if (pwdError) {
    throw new ApiError(400, pwdError);
  }
  if (!acceptedTerms) {
    throw new ApiError(400, "You must accept the terms and privacy notice.");
  }

  return { fullName, email, mobileNumber, password };
}

async function register(req, res) {
  const { fullName, email, mobileNumber, password } = validateRegistrationBody(req.body);

  const existing = await User.findOne({ email });
  if (existing) {
    throw new ApiError(409, "An account with this email already exists.");
  }

  const passwordHash = await bcrypt.hash(password, SALT_ROUNDS);

  // Public registration ALWAYS creates a standard "user" account.
  const user = await User.create({
    fullName,
    email,
    mobileNumber,
    passwordHash,
    role: "user",
    isActive: true,
    acceptedTermsAt: new Date(),
  });

  // Initialize an empty emergency card for convenience.
  await EmergencyCard.create({
    userId: user._id,
    profile: { fullName },
  });

  const token = signAccessToken(user);
  await recordAudit({
    eventType: "user_registered",
    actorId: user._id,
    targetId: user._id,
    succeeded: true,
    note: "Standard user registered.",
  });

  res.status(201).json({
    success: true,
    token,
    user: user.toSafeJSON(),
  });
}

async function performLogin(req, res, { requireAdmin = false } = {}) {
  const email = cleanString(req.body?.email, 120).toLowerCase();
  const password = typeof req.body?.password === "string" ? req.body.password : "";

  if (!isValidEmail(email) || !password) {
    throw new ApiError(400, "Valid email and password are required.");
  }

  const user = await User.findOne({ email }).select("+passwordHash");
  if (!user) {
    await recordAudit({
      eventType: "login_failed",
      actorId: "anonymous",
      succeeded: false,
      note: "Login failed for unknown email.",
    });
    throw new ApiError(401, "Invalid email or password.");
  }

  const matches = await bcrypt.compare(password, user.passwordHash);
  if (!matches) {
    await recordAudit({
      eventType: "login_failed",
      actorId: user._id,
      succeeded: false,
      note: "Login failed due to invalid password.",
    });
    throw new ApiError(401, "Invalid email or password.");
  }

  if (!user.isActive) {
    await recordAudit({
      eventType: "login_failed",
      actorId: user._id,
      succeeded: false,
      note: "Blocked login for deactivated account.",
    });
    throw new ApiError(403, "This account is deactivated.");
  }

  if (requireAdmin && user.role !== "admin") {
    await recordAudit({
      eventType: "unauthorized_access",
      actorId: user._id,
      succeeded: false,
      note: "Standard user attempted admin login.",
    });
    throw new ApiError(403, "Administrator access required.");
  }

  user.lastLoginAt = new Date();
  await user.save();

  const token = signAccessToken(user);
  await recordAudit({
    eventType: "login_succeeded",
    actorId: user._id,
    succeeded: true,
    note: requireAdmin ? "Admin login succeeded." : "User login succeeded.",
  });

  res.json({
    success: true,
    token,
    user: user.toSafeJSON(),
  });
}

async function login(req, res) {
  return performLogin(req, res, { requireAdmin: false });
}

async function adminLogin(req, res) {
  return performLogin(req, res, { requireAdmin: true });
}

async function provisionAdmin(req, res) {
  const configuredCode = env.adminProvisionCode;
  if (!configuredCode) {
    throw new ApiError(
      403,
      "Admin provisioning is disabled. Set ADMIN_PROVISION_CODE in backend/.env to authorize setup."
    );
  }

  const suppliedCode = cleanString(req.body?.provisioningCode, 200);
  if (!timingSafeMatch(suppliedCode, configuredCode)) {
    await recordAudit({
      eventType: "unauthorized_access",
      actorId: "unauthenticated",
      succeeded: false,
      note: "Rejected admin provisioning attempt with invalid code.",
    });
    throw new ApiError(403, "Invalid provisioning code.");
  }

  const { fullName, email, mobileNumber, password } = validateRegistrationBody(req.body);
  const existing = await User.findOne({ email });
  if (existing) {
    throw new ApiError(409, "An account with this email already exists.");
  }

  const passwordHash = await bcrypt.hash(password, SALT_ROUNDS);
  const admin = await User.create({
    fullName,
    email,
    mobileNumber,
    passwordHash,
    role: "admin",
    isActive: true,
    acceptedTermsAt: new Date(),
  });

  await recordAudit({
    eventType: "admin_provisioned",
    actorId: "provisioning-authority",
    targetId: admin._id,
    succeeded: true,
    note: "Administrator account provisioned.",
  });

  res.status(201).json({
    success: true,
    user: admin.toSafeJSON(),
  });
}

async function getMe(req, res) {
  res.json({
    success: true,
    user: req.user.toSafeJSON(),
  });
}

async function updateProfile(req, res) {
  const updates = {};
  if (req.body?.fullName !== undefined) {
    const name = cleanString(req.body.fullName, 80);
    if (name.length < 2) {
      throw new ApiError(400, "Full name must be at least 2 characters.");
    }
    updates.fullName = name;
  }
  if (req.body?.mobileNumber !== undefined) {
    const phone = cleanString(req.body.mobileNumber, 20);
    if (!isValidPhone(phone)) {
      throw new ApiError(400, "Enter a valid mobile number.");
    }
    updates.mobileNumber = phone;
  }
  if (req.body?.preferredLanguage !== undefined) {
    updates.preferredLanguage = cleanString(req.body.preferredLanguage, 40) || "English";
  }
  if (req.body?.homeAddress !== undefined) {
    updates.homeAddress = cleanString(req.body.homeAddress, 250);
  }
  if (req.body?.workplaceAddress !== undefined) {
    updates.workplaceAddress = cleanString(req.body.workplaceAddress, 250);
  }

  const user = await User.findByIdAndUpdate(req.user._id, updates, {
    returnDocument: "after",
    runValidators: true,
  });

  await recordAudit({
    eventType: "profile_updated",
    actorId: req.user._id,
    targetId: req.user._id,
    succeeded: true,
    note: "User updated profile fields.",
  });

  res.json({
    success: true,
    user: user.toSafeJSON(),
  });
}

async function changePassword(req, res) {
  const currentPassword =
    typeof req.body?.currentPassword === "string" ? req.body.currentPassword : "";
  const newPassword =
    typeof req.body?.newPassword === "string" ? req.body.newPassword : "";

  const pwdError = validatePasswordStrength(newPassword);
  if (pwdError) {
    throw new ApiError(400, pwdError);
  }

  const user = await User.findById(req.user._id).select("+passwordHash");
  const matches = await bcrypt.compare(currentPassword, user.passwordHash);
  if (!matches) {
    await recordAudit({
      eventType: "password_changed",
      actorId: req.user._id,
      targetId: req.user._id,
      succeeded: false,
      note: "Password change rejected: current password mismatch.",
    });
    throw new ApiError(401, "Current password is incorrect.");
  }

  user.passwordHash = await bcrypt.hash(newPassword, SALT_ROUNDS);
  await user.save();

  await recordAudit({
    eventType: "password_changed",
    actorId: req.user._id,
    targetId: req.user._id,
    succeeded: true,
    note: "Password changed.",
  });

  res.json({
    success: true,
    message: "Password updated successfully.",
  });
}

module.exports = {
  register,
  login,
  adminLogin,
  provisionAdmin,
  getMe,
  updateProfile,
  changePassword,
};
