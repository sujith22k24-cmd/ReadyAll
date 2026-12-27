const mongoose = require("mongoose");

const emergencyCardSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      unique: true,
      index: true,
    },
    profile: {
      fullName: { type: String, default: "", trim: true, maxlength: 80 },
      preferredLanguage: { type: String, default: "English", trim: true, maxlength: 40 },
      homeAddress: { type: String, default: "", trim: true, maxlength: 250 },
      workplaceAddress: { type: String, default: "", trim: true, maxlength: 250 },
      bloodType: { type: String, default: "", trim: true, maxlength: 15 },
      criticalAlert: { type: String, default: "", trim: true, maxlength: 300 },
      notes: { type: String, default: "", trim: true, maxlength: 600 },
    },
    mobility: {
      mobilityAids: { type: String, default: "", trim: true, maxlength: 400 },
      stairOrLiftConstraints: { type: String, default: "", trim: true, maxlength: 400 },
      transferAssistanceNotes: { type: String, default: "", trim: true, maxlength: 400 },
      powerOrBatteryNeeds: { type: String, default: "", trim: true, maxlength: 400 },
      serviceAnimalInfo: { type: String, default: "", trim: true, maxlength: 300 },
      additionalNotes: { type: String, default: "", trim: true, maxlength: 600 },
    },
    medical: {
      conditions: { type: String, default: "", trim: true, maxlength: 500 },
      medications: { type: String, default: "", trim: true, maxlength: 500 },
      allergies: { type: String, default: "", trim: true, maxlength: 400 },
      implantsOrDevices: { type: String, default: "", trim: true, maxlength: 400 },
      physicianContact: { type: String, default: "", trim: true, maxlength: 200 },
      hospitalPreference: { type: String, default: "", trim: true, maxlength: 200 },
      criticalInstructions: { type: String, default: "", trim: true, maxlength: 600 },
    },
    communication: {
      preferredMethods: { type: String, default: "", trim: true, maxlength: 400 },
      hearingOrVisionNotes: { type: String, default: "", trim: true, maxlength: 400 },
      cognitiveOrSensoryCues: { type: String, default: "", trim: true, maxlength: 400 },
      deEscalationTips: { type: String, default: "", trim: true, maxlength: 400 },
      keyPhrases: { type: String, default: "", trim: true, maxlength: 500 },
      interpreterInfo: { type: String, default: "", trim: true, maxlength: 300 },
    },
  },
  {
    timestamps: true,
  }
);

emergencyCardSchema.methods.toClientJSON = function toClientJSON() {
  return {
    id: String(this._id),
    userId: String(this.userId),
    profile: this.profile,
    mobility: this.mobility,
    medical: this.medical,
    communication: this.communication,
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model("EmergencyCard", emergencyCardSchema);
