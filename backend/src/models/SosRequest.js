const mongoose = require("mongoose");

const sosRequestSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    description: {
      type: String,
      required: true,
      trim: true,
      maxlength: 500,
    },
    assistanceNeeds: { type: [String], default: [] },
    contactIds: { type: [mongoose.Schema.Types.ObjectId], default: [] },
    consentConfirmed: { type: Boolean, required: true, default: true },
    location: {
      latitude: { type: Number, default: null },
      longitude: { type: Number, default: null },
      accuracyMeters: { type: Number, default: null },
      label: { type: String, default: "", trim: true, maxlength: 160 },
    },
    clientRequestId: {
      type: String,
      default: null,
      trim: true,
      maxlength: 100,
    },
    status: {
      type: String,
      enum: ["pending", "acknowledged", "resolved", "cancelled"],
      default: "pending",
    },
    note: { type: String, default: "", trim: true, maxlength: 300 },
  },
  { timestamps: true }
);

sosRequestSchema.index(
  { userId: 1, clientRequestId: 1 },
  {
    unique: true,
    partialFilterExpression: { clientRequestId: { $type: "string" } },
  }
);

sosRequestSchema.methods.toClientJSON = function toClientJSON() {
  return {
    id: String(this._id),
    userId: String(this.userId),
    description: this.description,
    assistanceNeeds: this.assistanceNeeds,
    contactIds: (this.contactIds || []).map(String),
    consentConfirmed: this.consentConfirmed,
    location: this.location,
    status: this.status,
    note: this.note,
    createdAt: this.createdAt,
    updatedAt: this.updatedAt,
  };
};

// Redacted view for admin monitoring (avoids unnecessary private medical notes).
sosRequestSchema.methods.toAdminJSON = function toAdminJSON() {
  return {
    id: String(this._id),
    userId: String(this.userId),
    assistanceNeedsCount: (this.assistanceNeeds || []).length,
    contactCount: (this.contactIds || []).length,
    status: this.status,
    hasLocation: this.location?.latitude != null && this.location?.longitude != null,
    createdAt: this.createdAt,
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model("SosRequest", sosRequestSchema);
