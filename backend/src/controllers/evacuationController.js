const EvacuationPlan = require("../models/EvacuationPlan");
const { ApiError } = require("../middleware/errorHandler");
const { cleanString, assertObjectId } = require("../middleware/validate");
const { recordAudit } = require("../utils/audit");

const VALID_TYPES = new Set(["home", "workplace"]);

function assertPlanType(locationType) {
  if (!VALID_TYPES.has(locationType)) {
    throw new ApiError(400, "locationType must be 'home' or 'workplace'.");
  }
}

async function listPlans(req, res) {
  const plans = await EvacuationPlan.find({ userId: req.user._id }).sort({ locationType: 1 });
  res.json({
    success: true,
    plans: plans.map((p) => p.toClientJSON()),
  });
}

async function getPlanByType(req, res) {
  const { locationType } = req.params;
  assertPlanType(locationType);

  const plan = await EvacuationPlan.findOne({ userId: req.user._id, locationType });
  res.json({
    success: true,
    plan: plan ? plan.toClientJSON() : null,
  });
}

async function upsertPlan(req, res) {
  const { locationType } = req.params;
  assertPlanType(locationType);

  const locationName =
    cleanString(req.body?.locationName, 120) ||
    (locationType === "workplace" ? "Workplace" : "Home");

  const update = {
    locationName,
    address: cleanString(req.body?.address, 250),
    primaryExit: cleanString(req.body?.primaryExit, 250),
    secondaryExit: cleanString(req.body?.secondaryExit, 250),
    assemblyPoint: cleanString(req.body?.assemblyPoint, 250),
    accessibilityBarriers: cleanString(req.body?.accessibilityBarriers, 500),
    utilityShutoffNotes: cleanString(req.body?.utilityShutoffNotes, 400),
    assistanceRoles: cleanString(req.body?.assistanceRoles, 400),
  };

  if (req.body?.markReviewed === true) {
    update.lastReviewedAt = new Date();
  }

  const plan = await EvacuationPlan.findOneAndUpdate(
    { userId: req.user._id, locationType },
    { $set: update, $setOnInsert: { userId: req.user._id, locationType } },
    { upsert: true, returnDocument: "after", runValidators: true }
  );

  await recordAudit({
    eventType: "plan_updated",
    actorId: req.user._id,
    targetId: plan._id,
    succeeded: true,
    note: `Updated ${locationType} evacuation plan.`,
  });

  res.json({
    success: true,
    plan: plan.toClientJSON(),
  });
}

async function deletePlan(req, res) {
  const { locationType } = req.params;
  assertPlanType(locationType);

  const deleted = await EvacuationPlan.findOneAndDelete({
    userId: req.user._id,
    locationType,
  });
  if (!deleted) {
    throw new ApiError(404, "Evacuation plan not found.");
  }

  await recordAudit({
    eventType: "plan_deleted",
    actorId: req.user._id,
    targetId: deleted._id,
    succeeded: true,
    note: `Deleted ${locationType} evacuation plan.`,
  });

  res.json({ success: true, message: "Evacuation plan deleted." });
}

async function addStep(req, res) {
  const { locationType } = req.params;
  assertPlanType(locationType);

  const title = cleanString(req.body?.title, 140);
  if (!title) {
    throw new ApiError(400, "Step title is required.");
  }

  let plan = await EvacuationPlan.findOne({ userId: req.user._id, locationType });
  if (!plan) {
    plan = await EvacuationPlan.create({
      userId: req.user._id,
      locationType,
      locationName: locationType === "workplace" ? "Workplace" : "Home",
    });
  }

  plan.steps.push({
    order: plan.steps.length,
    title,
    details: cleanString(req.body?.details, 500),
    isCompleted: Boolean(req.body?.isCompleted),
  });
  await plan.save();

  res.status(201).json({ success: true, plan: plan.toClientJSON() });
}

async function updateStep(req, res) {
  const { locationType, stepId } = req.params;
  assertPlanType(locationType);
  assertObjectId(stepId, "stepId");

  const plan = await EvacuationPlan.findOne({ userId: req.user._id, locationType });
  if (!plan) throw new ApiError(404, "Evacuation plan not found.");

  const step = plan.steps.id(stepId);
  if (!step) throw new ApiError(404, "Evacuation step not found.");

  if (req.body?.title !== undefined) {
    const title = cleanString(req.body.title, 140);
    if (!title) throw new ApiError(400, "Step title cannot be empty.");
    step.title = title;
  }
  if (req.body?.details !== undefined) {
    step.details = cleanString(req.body.details, 500);
  }
  if (req.body?.isCompleted !== undefined) {
    step.isCompleted = Boolean(req.body.isCompleted);
  }
  if (typeof req.body?.order === "number" && req.body.order >= 0) {
    step.order = Math.floor(req.body.order);
  }

  await plan.save();
  res.json({ success: true, plan: plan.toClientJSON() });
}

async function deleteStep(req, res) {
  const { locationType, stepId } = req.params;
  assertPlanType(locationType);
  assertObjectId(stepId, "stepId");

  const plan = await EvacuationPlan.findOne({ userId: req.user._id, locationType });
  if (!plan) throw new ApiError(404, "Evacuation plan not found.");

  const step = plan.steps.id(stepId);
  if (!step) throw new ApiError(404, "Evacuation step not found.");

  step.deleteOne();
  plan.steps.forEach((s, idx) => {
    s.order = idx;
  });
  await plan.save();
  res.json({ success: true, plan: plan.toClientJSON() });
}

async function addGoBagItem(req, res) {
  const { locationType } = req.params;
  assertPlanType(locationType);

  const label = cleanString(req.body?.label, 140);
  if (!label) throw new ApiError(400, "Checklist item label is required.");

  let plan = await EvacuationPlan.findOne({ userId: req.user._id, locationType });
  if (!plan) {
    plan = await EvacuationPlan.create({
      userId: req.user._id,
      locationType,
      locationName: locationType === "workplace" ? "Workplace" : "Home",
    });
  }

  plan.goBagItems.push({
    label,
    category: cleanString(req.body?.category, 60) || "Essentials",
    isPacked: Boolean(req.body?.isPacked),
  });
  await plan.save();
  res.status(201).json({ success: true, plan: plan.toClientJSON() });
}

async function updateGoBagItem(req, res) {
  const { locationType, itemId } = req.params;
  assertPlanType(locationType);
  assertObjectId(itemId, "itemId");

  const plan = await EvacuationPlan.findOne({ userId: req.user._id, locationType });
  if (!plan) throw new ApiError(404, "Evacuation plan not found.");

  const item = plan.goBagItems.id(itemId);
  if (!item) throw new ApiError(404, "Checklist item not found.");

  if (req.body?.label !== undefined) {
    const label = cleanString(req.body.label, 140);
    if (!label) throw new ApiError(400, "Label cannot be empty.");
    item.label = label;
  }
  if (req.body?.category !== undefined) {
    item.category = cleanString(req.body.category, 60) || "Essentials";
  }
  if (req.body?.isPacked !== undefined) {
    item.isPacked = Boolean(req.body.isPacked);
  }

  await plan.save();
  res.json({ success: true, plan: plan.toClientJSON() });
}

async function deleteGoBagItem(req, res) {
  const { locationType, itemId } = req.params;
  assertPlanType(locationType);
  assertObjectId(itemId, "itemId");

  const plan = await EvacuationPlan.findOne({ userId: req.user._id, locationType });
  if (!plan) throw new ApiError(404, "Evacuation plan not found.");

  const item = plan.goBagItems.id(itemId);
  if (!item) throw new ApiError(404, "Checklist item not found.");

  item.deleteOne();
  await plan.save();
  res.json({ success: true, plan: plan.toClientJSON() });
}

module.exports = {
  listPlans,
  getPlanByType,
  upsertPlan,
  deletePlan,
  addStep,
  updateStep,
  deleteStep,
  addGoBagItem,
  updateGoBagItem,
  deleteGoBagItem,
};
