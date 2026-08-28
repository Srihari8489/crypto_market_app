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

const getMarkets = async (currency = "inr") => {
  const response = await apiClient.get("/coins/markets", {
    params: {
      vs_currency: currency.toLowerCase(),
      order: "market_cap_desc",
      per_page: 250,
      page: 1,
      sparkline: false
    }
  });
  return response.data;
};

const getCoinById = async (id) => {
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
  return response.data;
};

const getCoinChart = async (id, currency = "inr", days = 7) => {
  const response = await apiClient.get(`/coins/${id}/market_chart`, {
    params: {
      vs_currency: currency.toLowerCase(),
      days: days
    }
  });
  return response.data;
};

const getGlobalData = async () => {
  const response = await apiClient.get("/global");
  return response.data;
};

module.exports = {
  getMarkets,
  getCoinById,
  getCoinChart,
  getGlobalData
};
