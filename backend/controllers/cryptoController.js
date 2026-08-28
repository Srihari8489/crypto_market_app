const coinGeckoService = require("../services/coinGeckoService");

const getCoins = async (req, res, next) => {
  try {
    const currency = req.query.currency || "inr";
    const search = req.query.search ? req.query.search.trim().toLowerCase() : "";
    const minPrice = req.query.minPrice ? parseFloat(req.query.minPrice) : null;
    const maxPrice = req.query.maxPrice ? parseFloat(req.query.maxPrice) : null;
    const sort = req.query.sort || "marketCapRank";
    const defaultOrder = (sort === "marketCapRank" || sort === "rank" || sort === "name") ? "asc" : "desc";
    const order = req.query.order ? req.query.order.toLowerCase() : defaultOrder;
    const page = parseInt(req.query.page, 10) || 1;
    const limit = parseInt(req.query.limit, 10) || 50;

    const rawData = await coinGeckoService.getMarkets(currency);

    let coins = rawData.map((coin) => ({
      id: coin.id,
      name: coin.name,
      symbol: coin.symbol.toUpperCase(),
      image: coin.image,
      currentPrice: coin.current_price,
      marketCap: coin.market_cap,
      marketCapRank: coin.market_cap_rank,
      totalVolume: coin.total_volume,
      priceChange24h: coin.price_change_24h,
      priceChangePercentage24h: coin.price_change_percentage_24h,
      circulatingSupply: coin.circulating_supply,
      totalSupply: coin.total_supply,
      maxSupply: coin.max_supply,
      lastUpdated: coin.last_updated
    }));

    if (search) {
      coins = coins.filter(
        (coin) =>
          coin.name.toLowerCase().includes(search) ||
          coin.symbol.toLowerCase().includes(search) ||
          coin.id.toLowerCase().includes(search)
      );
    }

    if (minPrice !== null && !isNaN(minPrice)) {
      coins = coins.filter((coin) => coin.currentPrice >= minPrice);
    }

    if (maxPrice !== null && !isNaN(maxPrice)) {
      coins = coins.filter((coin) => coin.currentPrice <= maxPrice);
    }

    const sortFields = {
      price: "currentPrice",
      currentPrice: "currentPrice",
      marketCap: "marketCap",
      market_cap: "marketCap",
      rank: "marketCapRank",
      marketCapRank: "marketCapRank",
      name: "name",
      change24h: "priceChangePercentage24h",
      volume: "totalVolume"
    };

    const sortKey = sortFields[sort] || "marketCapRank";

    coins.sort((a, b) => {
      let valA = a[sortKey];
      let valB = b[sortKey];

      if (valA === null || valA === undefined) return 1;
      if (valB === null || valB === undefined) return -1;

      if (typeof valA === "string") {
        return order === "asc"
          ? valA.localeCompare(valB)
          : valB.localeCompare(valA);
      }

      return order === "asc" ? valA - valB : valB - valA;
    });

    const startIndex = (page - 1) * limit;
    const paginatedCoins = coins.slice(startIndex, startIndex + limit);

    res.json({
      success: true,
      data: paginatedCoins
    });
  } catch (error) {
    next(error);
  }
};

const getCoinById = async (req, res, next) => {
  try {
    const { id } = req.params;
    const currency = (req.query.currency || "inr").toLowerCase();

    if (!id) {
      return res.status(400).json({
        success: false,
        message: "Coin ID is required"
      });
    }

    const data = await coinGeckoService.getCoinById(id);

    const formattedData = {
      id: data.id,
      name: data.name,
      symbol: data.symbol?.toUpperCase(),
      description: data.description?.en ? data.description.en.replace(/<[^>]*>?/gm, "").trim() : "",
      image: data.image?.large || data.image?.small || "",
      marketCapRank: data.market_cap_rank,
      currentPrice: data.market_data?.current_price?.[currency] ?? 0,
      high24h: data.market_data?.high_24h?.[currency] ?? 0,
      low24h: data.market_data?.low_24h?.[currency] ?? 0,
      priceChange24h: data.market_data?.price_change_24h_in_currency?.[currency] ?? 0,
      priceChangePercentage24h: data.market_data?.price_change_percentage_24h ?? 0,
      priceChangePercentage7d: data.market_data?.price_change_percentage_7d ?? 0,
      priceChangePercentage30d: data.market_data?.price_change_percentage_30d ?? 0,
      priceChangePercentage1y: data.market_data?.price_change_percentage_1y ?? 0,
      marketCap: data.market_data?.market_cap?.[currency] ?? 0,
      totalVolume: data.market_data?.total_volume?.[currency] ?? 0,
      circulatingSupply: data.market_data?.circulating_supply ?? 0,
      totalSupply: data.market_data?.total_supply ?? 0,
      maxSupply: data.market_data?.max_supply ?? 0,
      ath: data.market_data?.ath?.[currency] ?? 0,
      atl: data.market_data?.atl?.[currency] ?? 0,
      lastUpdated: data.last_updated
    };

    res.json({
      success: true,
      data: formattedData
    });
  } catch (error) {
    next(error);
  }
};

const getCoinChart = async (req, res, next) => {
  try {
    const { id } = req.params;
    const currency = req.query.currency || "inr";
    const days = req.query.days || "7";

    const allowedDays = ["1", "7", "30", "365", "max"];
    if (!allowedDays.includes(String(days))) {
      return res.status(400).json({
        success: false,
        message: "Invalid days parameter. Allowed values: 1, 7, 30, 365, max"
      });
    }

    const data = await coinGeckoService.getCoinChart(id, currency, days);

    const chartPoints = (data.prices || []).map(([timestamp, price]) => ({
      timestamp,
      price
    }));

    res.json({
      success: true,
      data: chartPoints
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getCoins,
  getCoinById,
  getCoinChart
};
