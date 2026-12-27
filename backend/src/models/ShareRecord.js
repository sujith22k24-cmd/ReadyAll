const mongoose = require("mongoose");

const shareRecordSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    contactId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "TrustedContact",
      required: true,
    },
    contactName: { type: String, required: true, trim: true, maxlength: 80 },
    includedFields: { type: [String], default: [] },
    consentConfirmedAt: { type: Date, required: true, default: Date.now },
    revokedAt: { type: Date, default: null },
    status: {
      type: String,
      enum: ["active", "revoked"],
      default: "active",
    },
  },
  { timestamps: true }
);

shareRecordSchema.methods.toClientJSON = function toClientJSON() {
  return {
    id: String(this._id),
    userId: String(this.userId),
    contactId: String(this.contactId),
    contactName: this.contactName,
    includedFields: this.includedFields,
    consentConfirmedAt: this.consentConfirmedAt,
    revokedAt: this.revokedAt,
    status: this.status,
    createdAt: this.createdAt,
  };
};

module.exports = mongoose.model("ShareRecord", shareRecordSchema);
