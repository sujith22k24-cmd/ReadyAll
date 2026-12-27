const express = require("express");
const sosController = require("../controllers/sosController");
const { authenticate } = require("../middleware/auth");

const router = express.Router();

router.use(authenticate);
router.get("/", sosController.listMySos);
router.post("/", sosController.createSos);
router.patch("/:sosId/status", sosController.updateMySosStatus);

module.exports = router;
