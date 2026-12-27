const TrustedContact = require("../models/TrustedContact");
const ShareRecord = require("../models/ShareRecord");
const EmergencyCard = require("../models/EmergencyCard");
const EvacuationPlan = require("../models/EvacuationPlan");
const { ApiError } = require("../middleware/errorHandler");
const {
  cleanString,
  isValidEmail,
  isValidPhone,
  assertObjectId,
} = require("../middleware/validate");
const { buildShareSummary } = require("../utils/shareFormatter");
const { recordAudit } = require("../utils/audit");

const VALID_ROLES = new Set(["neighbour", "caregiver", "family", "responder", "warden"]);

async function listContacts(req, res) {
  const contacts = await TrustedContact.find({ userId: req.user._id }).sort({
    priority: 1,
    createdAt: 1,
  });
  res.json({
    success: true,
    contacts: contacts.map((c) => c.toClientJSON()),
  });
}

async function createContact(req, res) {
  const name = cleanString(req.body?.name, 80);
  const phone = cleanString(req.body?.phone, 20);
  const email = cleanString(req.body?.email, 120).toLowerCase();
  const role = cleanString(req.body?.role, 30) || "neighbour";

  if (name.length < 2) throw new ApiError(400, "Contact name is required.");
  if (!isValidPhone(phone)) throw new ApiError(400, "Enter a valid phone number.");
  if (email && !isValidEmail(email)) throw new ApiError(400, "Enter a valid email address.");
  if (!VALID_ROLES.has(role)) throw new ApiError(400, "Invalid contact role.");

  const contact = await TrustedContact.create({
    userId: req.user._id,
    name,
    role,
    phone,
    email,
    notes: cleanString(req.body?.notes, 300),
    priority: Math.max(1, Math.min(99, Number(req.body?.priority) || 1)),
    shareMobility: req.body?.shareMobility !== undefined ? Boolean(req.body.shareMobility) : true,
    shareMedical: Boolean(req.body?.shareMedical), // Opt-in only
    shareCommunication:
      req.body?.shareCommunication !== undefined ? Boolean(req.body.shareCommunication) : true,
    shareEvacuation:
      req.body?.shareEvacuation !== undefined ? Boolean(req.body.shareEvacuation) : true,
  });

  await recordAudit({
    eventType: "contact_changed",
    actorId: req.user._id,
    targetId: contact._id,
    succeeded: true,
    note: "Created trusted contact.",
  });

  res.status(201).json({ success: true, contact: contact.toClientJSON() });
}

async function updateContact(req, res) {
  const { contactId } = req.params;
  assertObjectId(contactId, "contactId");

  const patch = {};
  if (req.body?.name !== undefined) {
    const name = cleanString(req.body.name, 80);
    if (name.length < 2) throw new ApiError(400, "Contact name is required.");
    patch.name = name;
  }
  if (req.body?.phone !== undefined) {
    const phone = cleanString(req.body.phone, 20);
    if (!isValidPhone(phone)) throw new ApiError(400, "Enter a valid phone number.");
    patch.phone = phone;
  }
  if (req.body?.email !== undefined) {
    const email = cleanString(req.body.email, 120).toLowerCase();
    if (email && !isValidEmail(email)) throw new ApiError(400, "Enter a valid email address.");
    patch.email = email;
  }
  if (req.body?.role !== undefined) {
    const role = cleanString(req.body.role, 30);
    if (!VALID_ROLES.has(role)) throw new ApiError(400, "Invalid contact role.");
    patch.role = role;
  }
  if (req.body?.notes !== undefined) patch.notes = cleanString(req.body.notes, 300);
  if (req.body?.priority !== undefined) {
    patch.priority = Math.max(1, Math.min(99, Number(req.body.priority) || 1));
  }
  for (const key of ["shareMobility", "shareMedical", "shareCommunication", "shareEvacuation"]) {
    if (req.body?.[key] !== undefined) patch[key] = Boolean(req.body[key]);
  }

  const contact = await TrustedContact.findOneAndUpdate(
    { _id: contactId, userId: req.user._id },
    patch,
    { returnDocument: "after", runValidators: true }
  );
  if (!contact) throw new ApiError(404, "Trusted contact not found.");

  await recordAudit({
    eventType: "contact_changed",
    actorId: req.user._id,
    targetId: contact._id,
    succeeded: true,
    note: "Updated trusted contact.",
  });

  res.json({ success: true, contact: contact.toClientJSON() });
}

async function deleteContact(req, res) {
  const { contactId } = req.params;
  assertObjectId(contactId, "contactId");

  const deleted = await TrustedContact.findOneAndDelete({
    _id: contactId,
    userId: req.user._id,
  });
  if (!deleted) throw new ApiError(404, "Trusted contact not found.");

  await recordAudit({
    eventType: "contact_changed",
    actorId: req.user._id,
    targetId: deleted._id,
    succeeded: true,
    note: "Deleted trusted contact.",
  });

  res.json({ success: true, message: "Contact deleted." });
}

async function previewShare(req, res) {
  const { contactId } = req.params;
  assertObjectId(contactId, "contactId");

  const contact = await TrustedContact.findOne({
    _id: contactId,
    userId: req.user._id,
  });
  if (!contact) throw new ApiError(404, "Trusted contact not found.");

  const [card, evacuationPlans] = await Promise.all([
    EmergencyCard.findOne({ userId: req.user._id }),
    EvacuationPlan.find({ userId: req.user._id }),
  ]);

  const result = buildShareSummary({
    user: req.user,
    card,
    evacuationPlans,
    contact,
  });

  res.json({
    success: true,
    contact: contact.toClientJSON(),
    ...result,
  });
}

async function createShare(req, res) {
  const { contactId } = req.params;
  assertObjectId(contactId, "contactId");

  if (req.body?.consentConfirmed !== true) {
    throw new ApiError(400, "Explicit consent confirmation is required before sharing.");
  }

  const contact = await TrustedContact.findOne({
    _id: contactId,
    userId: req.user._id,
  });
  if (!contact) throw new ApiError(404, "Trusted contact not found.");

  const [card, evacuationPlans] = await Promise.all([
    EmergencyCard.findOne({ userId: req.user._id }),
    EvacuationPlan.find({ userId: req.user._id }),
  ]);

  const { includedFields, summaryText } = buildShareSummary({
    user: req.user,
    card,
    evacuationPlans,
    contact,
  });

  const record = await ShareRecord.create({
    userId: req.user._id,
    contactId: contact._id,
    contactName: contact.name,
    includedFields,
    consentConfirmedAt: new Date(),
    status: "active",
  });

  await recordAudit({
    eventType: "share_created",
    actorId: req.user._id,
    targetId: contact._id,
    succeeded: true,
    note: `Shared fields: ${includedFields.join(", ")}`,
  });

  res.status(201).json({
    success: true,
    share: record.toClientJSON(),
    includedFields,
    summaryText,
  });
}

async function listShares(req, res) {
  const shares = await ShareRecord.find({ userId: req.user._id }).sort({ createdAt: -1 });
  res.json({
    success: true,
    shares: shares.map((s) => s.toClientJSON()),
  });
}

async function revokeShare(req, res) {
  const { shareId } = req.params;
  assertObjectId(shareId, "shareId");

  const share = await ShareRecord.findOneAndUpdate(
    { _id: shareId, userId: req.user._id },
    { status: "revoked", revokedAt: new Date() },
    { returnDocument: "after" }
  );
  if (!share) throw new ApiError(404, "Share record not found.");

  await recordAudit({
    eventType: "share_revoked",
    actorId: req.user._id,
    targetId: share._id,
    succeeded: true,
    note: "Revoked emergency share record.",
  });

  res.json({ success: true, share: share.toClientJSON() });
}

module.exports = {
  listContacts,
  createContact,
  updateContact,
  deleteContact,
  previewShare,
  createShare,
  listShares,
  revokeShare,
};
