const express = require("express");
const router = express.Router();
const {
  getCoins,
  getCoinById,
  getCoinChart
} = require("../controllers/cryptoController");

router.get("/", getCoins);
router.get("/:id/chart", getCoinChart);
router.get("/:id", getCoinById);

module.exports = router;
