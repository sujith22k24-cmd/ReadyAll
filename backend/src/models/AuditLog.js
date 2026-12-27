const mongoose = require("mongoose");

const auditLogSchema = new mongoose.Schema(
  {
    eventType: {
      type: String,
      required: true,
      enum: [
        "user_registered",
        "login_succeeded",
        "login_failed",
        "admin_provisioned",
        "profile_updated",
        "password_changed",
        "card_updated",
        "plan_updated",
        "plan_deleted",
        "contact_changed",
        "share_created",
        "share_revoked",
        "sos_created",
        "sos_updated",
        "role_changed",
        "account_status_changed",
        "unauthorized_access",
      ],
    },
    actorId: { type: String, required: true, maxlength: 80 },
    targetId: { type: String, default: null, maxlength: 80 },
    succeeded: { type: Boolean, required: true, default: true },
    note: { type: String, default: "", maxlength: 240 },
  },
  { timestamps: true }
);

auditLogSchema.methods.toClientJSON = function toClientJSON() {
  return {
    id: String(this._id),
    eventType: this.eventType,
    actorId: this.actorId,
    targetId: this.targetId,
    succeeded: this.succeeded,
    note: this.note,
    createdAt: this.createdAt,
  };
};

module.exports = mongoose.model("AuditLog", auditLogSchema);
