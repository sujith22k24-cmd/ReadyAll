const mongoose = require("mongoose");

const trustedContactSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    name: { type: String, required: true, trim: true, maxlength: 80 },
    role: {
      type: String,
      enum: ["neighbour", "caregiver", "family", "responder", "warden"],
      default: "neighbour",
    },
    phone: { type: String, required: true, trim: true, maxlength: 20 },
    email: { type: String, default: "", trim: true, lowercase: true, maxlength: 120 },
    notes: { type: String, default: "", trim: true, maxlength: 300 },
    priority: { type: Number, default: 1, min: 1, max: 99 },
    // Privacy defaults: non-medical basic help enabled; medical is opt-in only!
    shareMobility: { type: Boolean, default: true },
    shareMedical: { type: Boolean, default: false },
    shareCommunication: { type: Boolean, default: true },
    shareEvacuation: { type: Boolean, default: true },
  },
  { timestamps: true }
);

trustedContactSchema.methods.toClientJSON = function toClientJSON() {
  return {
    id: String(this._id),
    userId: String(this.userId),
    name: this.name,
    role: this.role,
    phone: this.phone,
    email: this.email,
    notes: this.notes,
    priority: this.priority,
    shareMobility: this.shareMobility,
    shareMedical: this.shareMedical,
    shareCommunication: this.shareCommunication,
    shareEvacuation: this.shareEvacuation,
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model("TrustedContact", trustedContactSchema);
