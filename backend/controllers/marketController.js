const coinGeckoService = require("../services/coinGeckoService");

const getGlobalMarket = async (req, res, next) => {
  try {
    const currency = (req.query.currency || "inr").toLowerCase();
    const result = await coinGeckoService.getGlobalData();
    const marketData = result.data;

    const formattedData = {
      totalMarketCap: marketData.total_market_cap?.[currency] ?? marketData.total_market_cap?.usd ?? 0,
      totalVolume: marketData.total_volume?.[currency] ?? marketData.total_volume?.usd ?? 0,
      bitcoinDominance: marketData.market_cap_percentage?.btc ?? 0,
      ethereumDominance: marketData.market_cap_percentage?.eth ?? 0,
      activeCryptocurrencies: marketData.active_cryptocurrencies ?? 0
    };

    res.json({
      success: true,
      data: formattedData
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getGlobalMarket
};
