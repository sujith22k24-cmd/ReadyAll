const express = require("express");
const contactController = require("../controllers/contactController");
const { authenticate } = require("../middleware/auth");

const router = express.Router();

router.use(authenticate);

// Share history routes placed before /:contactId to avoid path shadowing
router.get("/shares/history", contactController.listShares);
router.patch("/shares/:shareId/revoke", contactController.revokeShare);

router.get("/", contactController.listContacts);
router.post("/", contactController.createContact);
router.patch("/:contactId", contactController.updateContact);
router.delete("/:contactId", contactController.deleteContact);

router.get("/:contactId/share-preview", contactController.previewShare);
router.post("/:contactId/share", contactController.createShare);

module.exports = router;
