const express = require("express");
const emergencyCardController = require("../controllers/emergencyCardController");
const { authenticate } = require("../middleware/auth");

const router = express.Router();

router.use(authenticate);
router.get("/", emergencyCardController.getMyCard);
router.put("/", emergencyCardController.upsertMyCard);
router.get("/readiness", emergencyCardController.getReadiness);

module.exports = router;
