const mongoose = require("mongoose");

const stepSchema = new mongoose.Schema(
  {
    order: { type: Number, required: true, min: 0 },
    title: { type: String, required: true, trim: true, maxlength: 140 },
    details: { type: String, default: "", trim: true, maxlength: 500 },
    isCompleted: { type: Boolean, default: false },
  },
  { _id: true }
);

const checklistItemSchema = new mongoose.Schema(
  {
    label: { type: String, required: true, trim: true, maxlength: 140 },
    category: { type: String, default: "Essentials", trim: true, maxlength: 60 },
    isPacked: { type: Boolean, default: false },
  },
  { _id: true }
);

const evacuationPlanSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },
    locationType: {
      type: String,
      enum: ["home", "workplace"],
      required: true,
    },
    locationName: { type: String, required: true, trim: true, maxlength: 120 },
    address: { type: String, default: "", trim: true, maxlength: 250 },
    primaryExit: { type: String, default: "", trim: true, maxlength: 250 },
    secondaryExit: { type: String, default: "", trim: true, maxlength: 250 },
    assemblyPoint: { type: String, default: "", trim: true, maxlength: 250 },
    accessibilityBarriers: { type: String, default: "", trim: true, maxlength: 500 },
    utilityShutoffNotes: { type: String, default: "", trim: true, maxlength: 400 },
    assistanceRoles: { type: String, default: "", trim: true, maxlength: 400 },
    lastReviewedAt: { type: Date, default: null },
    steps: { type: [stepSchema], default: [] },
    goBagItems: { type: [checklistItemSchema], default: [] },
  },
  { timestamps: true }
);

evacuationPlanSchema.index({ userId: 1, locationType: 1 }, { unique: true });

evacuationPlanSchema.methods.toClientJSON = function toClientJSON() {
  return {
    id: String(this._id),
    userId: String(this.userId),
    locationType: this.locationType,
    locationName: this.locationName,
    address: this.address,
    primaryExit: this.primaryExit,
    secondaryExit: this.secondaryExit,
    assemblyPoint: this.assemblyPoint,
    accessibilityBarriers: this.accessibilityBarriers,
    utilityShutoffNotes: this.utilityShutoffNotes,
    assistanceRoles: this.assistanceRoles,
    lastReviewedAt: this.lastReviewedAt,
    steps: (this.steps || [])
      .slice()
      .sort((a, b) => a.order - b.order)
      .map((s) => ({
        id: String(s._id),
        order: s.order,
        title: s.title,
        details: s.details,
        isCompleted: s.isCompleted,
      })),
    goBagItems: (this.goBagItems || []).map((g) => ({
      id: String(g._id),
      label: g.label,
      category: g.category,
      isPacked: g.isPacked,
    })),
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model("EvacuationPlan", evacuationPlanSchema);
