const axios = require("axios");

const apiClient = axios.create({
  baseURL: process.env.COINGECKO_BASE_URL || "https://api.coingecko.com/api/v3",
  timeout: 10000,
  headers: {
    "Accept": "application/json",
    ...(process.env.COINGECKO_API_KEY && {
      "x-cg-demo-api-key": process.env.COINGECKO_API_KEY
    })
  }
});

// In-memory cache store
const cache = new Map();

const getCache = (key, ttlMs) => {
  const item = cache.get(key);
  if (!item) return null;
  const isFresh = Date.now() - item.timestamp < ttlMs;
  return { data: item.data, isFresh };
};

const setCache = (key, data) => {
  cache.set(key, { data, timestamp: Date.now() });
};

// 1. Get Markets List (TTL: 60 seconds)
const getMarkets = async (currency = "inr") => {
  const cacheKey = `markets_${currency.toLowerCase()}`;
  const cached = getCache(cacheKey, 60 * 1000);

  if (cached && cached.isFresh) {
    return cached.data;
  }

  try {
    const response = await apiClient.get("/coins/markets", {
      params: {
        vs_currency: currency.toLowerCase(),
        order: "market_cap_desc",
        per_page: 250,
        page: 1,
        sparkline: false
      }
    });

    setCache(cacheKey, response.data);
    return response.data;
  } catch (error) {
    // If CoinGecko rate limits (429) or fails, fallback to stale cache if available
    if (cached && cached.data) {
      console.warn(`\x1b[33m[WARN] CoinGecko rate limited (429) on markets. Serving cached data for ${currency}.\x1b[0m`);
      return cached.data;
    }
    throw error;
  }
};

// 2. Get Coin Details by ID (TTL: 120 seconds)
const getCoinById = async (id) => {
  const cacheKey = `coin_${id.toLowerCase()}`;
  const cached = getCache(cacheKey, 120 * 1000);

  if (cached && cached.isFresh) {
    return cached.data;
  }

  try {
    const response = await apiClient.get(`/coins/${id}`, {
      params: {
        localization: false,
        tickers: false,
        market_data: true,
        community_data: false,
        developer_data: false,
        sparkline: false
      }
    });

    setCache(cacheKey, response.data);
    return response.data;
  } catch (error) {
    if (cached && cached.data) {
      console.warn(`\x1b[33m[WARN] CoinGecko rate limited (429) on coin details (${id}). Serving cached data.\x1b[0m`);
      return cached.data;
    }
    throw error;
  }
};

// 3. Get Coin Chart Data (TTL: 300 seconds)
const getCoinChart = async (id, currency = "inr", days = 7) => {
  const normCurrency = currency.toLowerCase();
  const cacheKey = `chart_${id.toLowerCase()}_${normCurrency}_${days}`;
  const cached = getCache(cacheKey, 300 * 1000);

  if (cached && cached.isFresh) {
    return cached.data;
  }

  try {
    const response = await apiClient.get(`/coins/${id}/market_chart`, {
      params: {
        vs_currency: normCurrency,
        days: days
      }
    });

    setCache(cacheKey, response.data);
    return response.data;
  } catch (error) {
    if (cached && cached.data) {
      console.warn(`\x1b[33m[WARN] CoinGecko rate limited (429) on chart (${id}, ${days}d). Serving cached data.\x1b[0m`);
      return cached.data;
    }

    // Check if chart data exists in another currency for this timeframe and convert
    const fallbackCurrencies = ["inr", "usd", "eur"].filter((c) => c !== normCurrency);
    for (const altCurr of fallbackCurrencies) {
      const altKey = `chart_${id.toLowerCase()}_${altCurr}_${days}`;
      const altCached = getCache(altKey, 600 * 1000);
      if (altCached && altCached.data && altCached.data.prices) {
        // Approximate conversion rates for smooth chart curves on rate limit
        const rates = { inr: 87.5, usd: 1.0, eur: 0.92 };
        const fromRate = rates[altCurr] || 1.0;
        const toRate = rates[normCurrency] || 1.0;
        const multiplier = toRate / fromRate;

        const convertedPrices = altCached.data.prices.map(([time, p]) => [time, p * multiplier]);
        const convertedData = { ...altCached.data, prices: convertedPrices };
        console.warn(`\x1b[33m[WARN] Rate limit reached. Serving currency-converted chart fallback (${altCurr} -> ${normCurrency}).\x1b[0m`);
        setCache(cacheKey, convertedData);
        return convertedData;
      }
    }

    throw error;
  }
};

// 4. Get Global Market Data (TTL: 60 seconds)
const getGlobalData = async () => {
  const cacheKey = "global_market";
  const cached = getCache(cacheKey, 60 * 1000);

  if (cached && cached.isFresh) {
    return cached.data;
  }

  try {
    const response = await apiClient.get("/global");
    setCache(cacheKey, response.data);
    return response.data;
  } catch (error) {
    if (cached && cached.data) {
      console.warn(`\x1b[33m[WARN] CoinGecko rate limited (429) on global market data. Serving cached data.\x1b[0m`);
      return cached.data;
    }
    throw error;
  }
};

module.exports = {
  getMarkets,
  getCoinById,
  getCoinChart,
  getGlobalData
};
