/**
 * Builds a privacy-filtered emergency summary for a trusted contact.
 * Strictly omits any category not explicitly opted in by the user.
 */
function buildShareSummary({ user, card, evacuationPlans, contact }) {
  const lines = [];
  const includedFields = ["basic_identity"];

  lines.push("READYALL EMERGENCY INFORMATION BRIEF");
  lines.push(`Name: ${card?.profile?.fullName || user.fullName}`);
  if (user.mobileNumber) {
    lines.push(`Phone: ${user.mobileNumber}`);
  }
  if (card?.profile?.preferredLanguage) {
    lines.push(`Preferred Language: ${card.profile.preferredLanguage}`);
  }
  if (card?.profile?.criticalAlert) {
    lines.push(`ALERT: ${card.profile.criticalAlert}`);
  }

  if (contact.shareMobility && card?.mobility) {
    const m = card.mobility;
    const mLines = [];
    if (m.mobilityAids) mLines.push(`Mobility Aids: ${m.mobilityAids}`);
    if (m.stairOrLiftConstraints) mLines.push(`Stairs/Lift: ${m.stairOrLiftConstraints}`);
    if (m.transferAssistanceNotes) mLines.push(`Transfer Help: ${m.transferAssistanceNotes}`);
    if (m.powerOrBatteryNeeds) mLines.push(`Power/Battery: ${m.powerOrBatteryNeeds}`);
    if (m.serviceAnimalInfo) mLines.push(`Service Animal: ${m.serviceAnimalInfo}`);
    if (m.additionalNotes) mLines.push(`Notes: ${m.additionalNotes}`);
    if (mLines.length > 0) {
      includedFields.push("mobility");
      lines.push("", "MOBILITY NEEDS", ...mLines);
    }
  }

  if (contact.shareMedical && card?.medical) {
    const med = card.medical;
    const medLines = [];
    if (card?.profile?.bloodType) medLines.push(`Blood Type: ${card.profile.bloodType}`);
    if (med.conditions) medLines.push(`Conditions: ${med.conditions}`);
    if (med.allergies) medLines.push(`Allergies: ${med.allergies}`);
    if (med.medications) medLines.push(`Medications: ${med.medications}`);
    if (med.implantsOrDevices) medLines.push(`Devices/Implants: ${med.implantsOrDevices}`);
    if (med.physicianContact) medLines.push(`Doctor/Clinic: ${med.physicianContact}`);
    if (med.hospitalPreference) medLines.push(`Hospital: ${med.hospitalPreference}`);
    if (med.criticalInstructions) medLines.push(`Instructions: ${med.criticalInstructions}`);
    if (medLines.length > 0) {
      includedFields.push("medical");
      lines.push("", "MEDICAL INFORMATION", ...medLines);
    }
  }

  if (contact.shareCommunication && card?.communication) {
    const c = card.communication;
    const cLines = [];
    if (c.preferredMethods) cLines.push(`Preferred Methods: ${c.preferredMethods}`);
    if (c.hearingOrVisionNotes) cLines.push(`Hearing/Vision: ${c.hearingOrVisionNotes}`);
    if (c.cognitiveOrSensoryCues) cLines.push(`Sensory/Cues: ${c.cognitiveOrSensoryCues}`);
    if (c.deEscalationTips) cLines.push(`De-escalation: ${c.deEscalationTips}`);
    if (c.keyPhrases) cLines.push(`Key Phrases: ${c.keyPhrases}`);
    if (c.interpreterInfo) cLines.push(`Interpreter: ${c.interpreterInfo}`);
    if (cLines.length > 0) {
      includedFields.push("communication");
      lines.push("", "COMMUNICATION NEEDS", ...cLines);
    }
  }

  if (contact.shareEvacuation && Array.isArray(evacuationPlans) && evacuationPlans.length > 0) {
    const evLines = [];
    for (const plan of evacuationPlans) {
      const heading = plan.locationType === "workplace" ? "Workplace Plan" : "Home Plan";
      evLines.push(`[${heading}] ${plan.locationName || ""}`.trim());
      if (plan.address) evLines.push(`Address: ${plan.address}`);
      if (plan.primaryExit) evLines.push(`Primary Exit: ${plan.primaryExit}`);
      if (plan.secondaryExit) evLines.push(`Backup Exit: ${plan.secondaryExit}`);
      if (plan.assemblyPoint) evLines.push(`Assembly Point: ${plan.assemblyPoint}`);
      if (plan.accessibilityBarriers) evLines.push(`Barriers: ${plan.accessibilityBarriers}`);
      if (plan.utilityShutoffNotes) evLines.push(`Shutoffs: ${plan.utilityShutoffNotes}`);
      if (plan.assistanceRoles) evLines.push(`Assistance: ${plan.assistanceRoles}`);
    }
    if (evLines.length > 0) {
      includedFields.push("evacuation");
      lines.push("", "EVACUATION PLAN", ...evLines);
    }
  }

  return {
    includedFields,
    summaryText: lines.join("\n"),
  };
}

module.exports = { buildShareSummary };
