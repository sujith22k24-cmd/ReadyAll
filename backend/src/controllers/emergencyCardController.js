const EmergencyCard = require("../models/EmergencyCard");
const EvacuationPlan = require("../models/EvacuationPlan");
const TrustedContact = require("../models/TrustedContact");
const { cleanString } = require("../middleware/validate");
const { recordAudit } = require("../utils/audit");

function pickSection(source, allowedKeys) {
  if (!source || typeof source !== "object") return null;
  const out = {};
  for (const [key, maxLen] of Object.entries(allowedKeys)) {
    if (source[key] !== undefined) {
      out[key] = cleanString(source[key], maxLen);
    }
  }
  return out;
}

function computeReadiness({ card, plans, contactCount }) {
  const hasAny = (obj, keys) =>
    obj ? keys.some((k) => String(obj[k] || "").trim().length > 0) : false;

  const profileDone = hasAny(card?.profile, ["fullName", "homeAddress", "bloodType", "criticalAlert"]);
  const mobilityDone = hasAny(card?.mobility, ["mobilityAids", "stairOrLiftConstraints", "transferAssistanceNotes", "powerOrBatteryNeeds", "serviceAnimalInfo"]);
  const medicalDone = hasAny(card?.medical, ["conditions", "medications", "allergies", "criticalInstructions"]);
  const communicationDone = hasAny(card?.communication, ["preferredMethods", "hearingOrVisionNotes", "deEscalationTips", "keyPhrases"]);

  const homePlan = plans.find((p) => p.locationType === "home");
  const workPlan = plans.find((p) => p.locationType === "workplace");
  const homeDone = Boolean(homePlan && (homePlan.primaryExit || homePlan.assemblyPoint || (homePlan.steps || []).length > 0));
  const workDone = Boolean(workPlan && (workPlan.primaryExit || workPlan.assemblyPoint || (workPlan.steps || []).length > 0));
  const contactsDone = contactCount > 0;

  const sections = {
    profile: profileDone,
    mobility: mobilityDone,
    medical: medicalDone,
    communication: communicationDone,
    homePlan: homeDone,
    workplacePlan: workDone,
    contacts: contactsDone,
  };

  const completed = Object.values(sections).filter(Boolean).length;
  const total = Object.keys(sections).length;
  return {
    percentage: Math.round((completed / total) * 100),
    completedSections: completed,
    totalSections: total,
    sections,
  };
}

async function getMyCard(req, res) {
  let card = await EmergencyCard.findOne({ userId: req.user._id });
  if (!card) {
    card = await EmergencyCard.create({
      userId: req.user._id,
      profile: { fullName: req.user.fullName, preferredLanguage: req.user.preferredLanguage },
    });
  }
  res.json({
    success: true,
    card: card.toClientJSON(),
  });
}

async function upsertMyCard(req, res) {
  const existing = await EmergencyCard.findOne({ userId: req.user._id });
  const base = existing || new EmergencyCard({ userId: req.user._id });

  const profilePatch = pickSection(req.body?.profile, {
    fullName: 80,
    preferredLanguage: 40,
    homeAddress: 250,
    workplaceAddress: 250,
    bloodType: 15,
    criticalAlert: 300,
    notes: 600,
  });
  if (profilePatch) Object.assign(base.profile, profilePatch);

  const mobilityPatch = pickSection(req.body?.mobility, {
    mobilityAids: 400,
    stairOrLiftConstraints: 400,
    transferAssistanceNotes: 400,
    powerOrBatteryNeeds: 400,
    serviceAnimalInfo: 300,
    additionalNotes: 600,
  });
  if (mobilityPatch) Object.assign(base.mobility, mobilityPatch);

  const medicalPatch = pickSection(req.body?.medical, {
    conditions: 500,
    medications: 500,
    allergies: 400,
    implantsOrDevices: 400,
    physicianContact: 200,
    hospitalPreference: 200,
    criticalInstructions: 600,
  });
  if (medicalPatch) Object.assign(base.medical, medicalPatch);

  const commPatch = pickSection(req.body?.communication, {
    preferredMethods: 400,
    hearingOrVisionNotes: 400,
    cognitiveOrSensoryCues: 400,
    deEscalationTips: 400,
    keyPhrases: 500,
    interpreterInfo: 300,
  });
  if (commPatch) Object.assign(base.communication, commPatch);

  await base.save();

  await recordAudit({
    eventType: "card_updated",
    actorId: req.user._id,
    targetId: base._id,
    succeeded: true,
    note: "Emergency card updated.",
  });

  res.json({
    success: true,
    card: base.toClientJSON(),
  });
}

async function getReadiness(req, res) {
  const [card, plans, contactCount] = await Promise.all([
    EmergencyCard.findOne({ userId: req.user._id }),
    EvacuationPlan.find({ userId: req.user._id }),
    TrustedContact.countDocuments({ userId: req.user._id }),
  ]);

  res.json({
    success: true,
    readiness: computeReadiness({ card, plans, contactCount }),
  });
}

module.exports = { getMyCard, upsertMyCard, getReadiness, computeReadiness };
