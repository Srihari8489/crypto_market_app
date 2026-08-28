const express = require("express");
const router = express.Router();
const { getGlobalMarket } = require("../controllers/marketController");

router.get("/global", getGlobalMarket);

module.exports = router;
