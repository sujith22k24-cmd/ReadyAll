const express = require("express");
const evacuationController = require("../controllers/evacuationController");
const { authenticate } = require("../middleware/auth");

const router = express.Router();

router.use(authenticate);
router.get("/", evacuationController.listPlans);
router.get("/:locationType", evacuationController.getPlanByType);
router.put("/:locationType", evacuationController.upsertPlan);
router.delete("/:locationType", evacuationController.deletePlan);

router.post("/:locationType/steps", evacuationController.addStep);
router.patch("/:locationType/steps/:stepId", evacuationController.updateStep);
router.delete("/:locationType/steps/:stepId", evacuationController.deleteStep);

router.post("/:locationType/go-bag", evacuationController.addGoBagItem);
router.patch("/:locationType/go-bag/:itemId", evacuationController.updateGoBagItem);
router.delete("/:locationType/go-bag/:itemId", evacuationController.deleteGoBagItem);

module.exports = router;
