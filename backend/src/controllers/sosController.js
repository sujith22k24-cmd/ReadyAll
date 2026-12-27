const SosRequest = require("../models/SosRequest");
const TrustedContact = require("../models/TrustedContact");
const { ApiError } = require("../middleware/errorHandler");
const { cleanString, assertObjectId } = require("../middleware/validate");
const { recordAudit } = require("../utils/audit");

async function createSos(req, res) {
  if (req.body?.consentConfirmed !== true) {
    throw new ApiError(400, "Please confirm SOS activation and sharing consent.");
  }

  const description =
    cleanString(req.body?.description, 500) || "Emergency assistance requested via ReadyAll.";
  const assistanceNeeds = Array.isArray(req.body?.assistanceNeeds)
    ? req.body.assistanceNeeds.map((v) => cleanString(v, 80)).filter(Boolean).slice(0, 12)
    : [];

  let validContactIds = [];
  if (Array.isArray(req.body?.contactIds) && req.body.contactIds.length > 0) {
    for (const id of req.body.contactIds) {
      assertObjectId(String(id), "contactId");
    }
    const ownedContacts = await TrustedContact.find({
      _id: { $in: req.body.contactIds },
      userId: req.user._id,
    }).select("_id");
    validContactIds = ownedContacts.map((c) => c._id);
  }

  const loc = req.body?.location;
  const location =
    loc && typeof loc === "object"
      ? {
          latitude: typeof loc.latitude === "number" ? loc.latitude : null,
          longitude: typeof loc.longitude === "number" ? loc.longitude : null,
          accuracyMeters:
            typeof loc.accuracyMeters === "number" ? loc.accuracyMeters : null,
          label: cleanString(loc.label, 160),
        }
      : { latitude: null, longitude: null, accuracyMeters: null, label: "" };

  const clientRequestId = cleanString(req.body?.clientRequestId, 100) || null;
  if (clientRequestId) {
    const existing = await SosRequest.findOne({
      userId: req.user._id,
      clientRequestId,
    });
    if (existing) {
      return res.status(200).json({
        success: true,
        duplicate: true,
        sos: existing.toClientJSON(),
      });
    }
  }

  const sos = await SosRequest.create({
    userId: req.user._id,
    clientRequestId,
    description,
    assistanceNeeds,
    contactIds: validContactIds,
    consentConfirmed: true,
    location,
    status: "pending",
    note:
      "Recorded in ReadyAll backend. ReadyAll does not dispatch emergency services automatically — call local emergency services directly if in immediate danger.",
  });

  await recordAudit({
    eventType: "sos_created",
    actorId: req.user._id,
    targetId: sos._id,
    succeeded: true,
    note: "SOS request logged (manual contact required for dispatch).",
  });

  res.status(201).json({
    success: true,
    sos: sos.toClientJSON(),
  });
}

async function listMySos(req, res) {
  const requests = await SosRequest.find({ userId: req.user._id }).sort({ createdAt: -1 });
  res.json({
    success: true,
    requests: requests.map((r) => r.toClientJSON()),
  });
}

async function updateMySosStatus(req, res) {
  const { sosId } = req.params;
  assertObjectId(sosId, "sosId");

  const nextStatus = cleanString(req.body?.status, 30);
  if (!["resolved", "cancelled"].includes(nextStatus)) {
    throw new ApiError(400, "Users can only set SOS status to 'resolved' or 'cancelled'.");
  }

  const sos = await SosRequest.findOneAndUpdate(
    { _id: sosId, userId: req.user._id },
    { status: nextStatus },
    { returnDocument: "after" }
  );
  if (!sos) throw new ApiError(404, "SOS request not found.");

  await recordAudit({
    eventType: "sos_updated",
    actorId: req.user._id,
    targetId: sos._id,
    succeeded: true,
    note: `User changed SOS status to ${nextStatus}.`,
  });

  res.json({ success: true, sos: sos.toClientJSON() });
}

module.exports = { createSos, listMySos, updateMySosStatus };
