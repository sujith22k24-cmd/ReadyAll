const mongoose = require("mongoose");

const userSchema = new mongoose.Schema(
  {
    fullName: {
      type: String,
      required: true,
      trim: true,
      minlength: 2,
      maxlength: 80,
    },
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
      maxlength: 120,
    },
    mobileNumber: {
      type: String,
      required: true,
      trim: true,
      maxlength: 20,
    },
    passwordHash: {
      type: String,
      required: true,
      select: false,
    },
    role: {
      type: String,
      enum: ["user", "admin"],
      default: "user",
    },
    isActive: {
      type: Boolean,
      default: true,
    },
    preferredLanguage: {
      type: String,
      default: "English",
      trim: true,
      maxlength: 40,
    },
    homeAddress: {
      type: String,
      default: "",
      trim: true,
      maxlength: 250,
    },
    workplaceAddress: {
      type: String,
      default: "",
      trim: true,
      maxlength: 250,
    },
    acceptedTermsAt: {
      type: Date,
      required: true,
      default: Date.now,
    },
    lastLoginAt: {
      type: Date,
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

userSchema.methods.toSafeJSON = function toSafeJSON() {
  return {
    id: String(this._id),
    fullName: this.fullName,
    email: this.email,
    mobileNumber: this.mobileNumber,
    role: this.role,
    isActive: this.isActive,
    preferredLanguage: this.preferredLanguage,
    homeAddress: this.homeAddress,
    workplaceAddress: this.workplaceAddress,
    acceptedTermsAt: this.acceptedTermsAt,
    lastLoginAt: this.lastLoginAt,
    createdAt: this.createdAt,
    updatedAt: this.updatedAt,
  };
};

module.exports = mongoose.model("User", userSchema);
