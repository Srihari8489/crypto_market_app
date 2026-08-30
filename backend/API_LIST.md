# Crypto Market API Documentation

Comprehensive API reference and documentation for the Crypto Market App Backend.

- **Base URL (Local)**: `http://localhost:5000`
- **Port**: Configurable via `PORT` in `.env` (Default: `5000`)
- **Third-Party Provider**: CoinGecko API (`https://api.coingecko.com/api/v3`)
- **Default Headers**:
  - `Content-Type: application/json`
  - `Accept: application/json`

---

## 📌 Summary Table of Endpoints

| # | Method | Endpoint | Description | Query Parameters |
|---|--------|----------|-------------|------------------|
| 1 | `GET` | `/` | API Health Check | None |
| 2 | `GET` | `/api/coins` | Get Paginated List of Coins (with search, filter & sort) | `currency`, `search`, `minPrice`, `maxPrice`, `sort`, `order`, `page`, `limit` |
| 3 | `GET` | `/api/coins/:id` | Get Detailed Coin Information | `currency` |
| 4 | `GET` | `/api/coins/:id/chart` | Get Historical Price Chart Data | `currency`, `days` |
| 5 | `GET` | `/api/market/global` | Get Global Cryptocurrency Market Metrics | `currency` |

---

## 🛠 Endpoints Details

### 1. Health Check
Checks if the backend API service is running.

- **Method**: `GET`
- **URL**: `http://localhost:5000/`
- **Authentication**: None
- **Request Headers**: None
- **Request Body**: None

#### Response (200 OK)
```json
{
  "success": true,
  "message": "Crypto Market API is running"
}
```

---

### 2. Get Coins List
Retrieves a list of cryptocurrencies with live market data, multi-currency support, search, price range filtering, sorting, and pagination.

- **Method**: `GET`
- **URL**: `http://localhost:5000/api/coins`
- **Authentication**: None
- **Request Headers**: None
- **Request Body**: None

#### Query Parameters

| Parameter | Type | Required | Default | Allowed Values / Examples | Description |
|-----------|------|----------|---------|---------------------------|-------------|
| `currency` | string | No | `"inr"` | `inr`, `usd`, `eur`, `gbp`, `jpy`, etc. | Target fiat/crypto currency. |
| `search` | string | No | `""` | `bitcoin`, `eth`, `solana` | Filter by coin name, symbol, or ID (case-insensitive substring match). |
| `minPrice` | number | No | `null` | `100`, `0.5` | Minimum current price filter. |
| `maxPrice` | number | No | `null` | `50000`, `1000000` | Maximum current price filter. |
| `sort` | string | No | `"marketCapRank"` | `price`, `currentPrice`, `marketCap`, `market_cap`, `rank`, `marketCapRank`, `name`, `change24h`, `volume` | Field to sort results by. |
| `order` | string | No | `asc` / `desc` *(auto)* | `asc`, `desc` | Sort direction. Default is `asc` for `marketCapRank`, `rank`, `name`; `desc` for price, marketCap, volume, change24h. |
| `page` | integer | No | `1` | `1`, `2`, `3`... | Page number for pagination (1-indexed). |
| `limit` | integer | No | `50` | `10`, `25`, `50`, `100` | Number of items per page. |

#### Example Request
```http
GET /api/coins?currency=usd&search=bit&sort=price&order=desc&page=1&limit=10 HTTP/1.1
Host: localhost:5000
```

#### Response (200 OK)
```json
{
  "success": true,
  "data": [
    {
      "id": "bitcoin",
      "name": "Bitcoin",
      "symbol": "BTC",
      "image": "https://coin-images.coingecko.com/coins/images/1/large/bitcoin.png",
      "currentPrice": 88540.25,
      "marketCap": 1745890123456,
      "marketCapRank": 1,
      "totalVolume": 42589012345,
      "priceChange24h": 1250.5,
      "priceChangePercentage24h": 1.43,
      "circulatingSupply": 19785400,
      "totalSupply": 19785400,
      "maxSupply": 21000000,
      "lastUpdated": "2026-08-30T04:45:00.000Z"
    }
  ]
}
```

---

### 3. Get Coin Details by ID
Retrieves detailed metadata, sanitised HTML-free description, and price statistics for a specific cryptocurrency.

- **Method**: `GET`
- **URL**: `http://localhost:5000/api/coins/:id`
- **Authentication**: None
- **Request Headers**: None
- **Request Body**: None

#### Path Parameters

| Parameter | Type | Required | Example | Description |
|-----------|------|----------|---------|-------------|
| `id` | string | Yes | `bitcoin`, `ethereum`, `solana`, `cardano` | CoinGecko unique coin ID. |

#### Query Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `currency` | string | No | `"inr"` | Currency for pricing metrics (e.g., `inr`, `usd`, `eur`). |

#### Example Request
```http
GET /api/coins/bitcoin?currency=inr HTTP/1.1
Host: localhost:5000
```

#### Response (200 OK)
```json
{
  "success": true,
  "data": {
    "id": "bitcoin",
    "name": "Bitcoin",
    "symbol": "BTC",
    "description": "Bitcoin is the first decentralized digital currency. It was invented in 2008 by an unknown person or group of people using the name Satoshi Nakamoto.",
    "image": "https://coin-images.coingecko.com/coins/images/1/large/bitcoin.png",
    "marketCapRank": 1,
    "currentPrice": 7520000,
    "high24h": 7650000,
    "low24h": 7410000,
    "priceChange24h": 110000,
    "priceChangePercentage24h": 1.48,
    "priceChangePercentage7d": 4.12,
    "priceChangePercentage30d": 12.35,
    "priceChangePercentage1y": 135.8,
    "marketCap": 148500000000000,
    "totalVolume": 3600000000000,
    "circulatingSupply": 19785400,
    "totalSupply": 19785400,
    "maxSupply": 21000000,
    "ath": 8900000,
    "atl": 4500,
    "lastUpdated": "2026-08-30T04:45:00.000Z"
  }
}
```

#### Error Response (404 Not Found / Invalid ID)
```json
{
  "success": false,
  "message": "coin not found"
}
```

---

### 4. Get Coin Historical Chart Data
Retrieves historical price timestamps and values for graphing/charting a coin's performance over time.

- **Method**: `GET`
- **URL**: `http://localhost:5000/api/coins/:id/chart`
- **Authentication**: None
- **Request Headers**: None
- **Request Body**: None

#### Path Parameters

| Parameter | Type | Required | Example | Description |
|-----------|------|----------|---------|-------------|
| `id` | string | Yes | `bitcoin`, `ethereum` | CoinGecko unique coin ID. |

#### Query Parameters

| Parameter | Type | Required | Default | Allowed Values | Description |
|-----------|------|----------|---------|----------------|-------------|
| `currency` | string | No | `"inr"` | `inr`, `usd`, `eur`, etc. | Target currency for price data. |
| `days` | string / number | No | `"7"` | `1`, `7`, `30`, `365`, `max` | Time window duration for data points. |

#### Example Request
```http
GET /api/coins/bitcoin/chart?currency=inr&days=7 HTTP/1.1
Host: localhost:5000
```

#### Response (200 OK)
```json
{
  "success": true,
  "data": [
    {
      "timestamp": 1724457600000,
      "price": 7450123.45
    },
    {
      "timestamp": 1724544000000,
      "price": 7520450.80
    }
  ]
}
```

#### Error Response (400 Bad Request - Invalid Days Value)
```json
{
  "success": false,
  "message": "Invalid days parameter. Allowed values: 1, 7, 30, 365, max"
}
```

---

### 5. Get Global Market Data
Retrieves overall crypto market metrics including total market capitalization, aggregate 24h volume, Bitcoin dominance, Ethereum dominance, and total count of active cryptocurrencies.

- **Method**: `GET`
- **URL**: `http://localhost:5000/api/market/global`
- **Authentication**: None
- **Request Headers**: None
- **Request Body**: None

#### Query Parameters

| Parameter | Type | Required | Default | Example | Description |
|-----------|------|----------|---------|---------|-------------|
| `currency` | string | No | `"inr"` | `inr`, `usd`, `eur` | Currency for total market cap and volume. |

#### Example Request
```http
GET /api/market/global?currency=usd HTTP/1.1
Host: localhost:5000
```

#### Response (200 OK)
```json
{
  "success": true,
  "data": {
    "totalMarketCap": 2680450123890.45,
    "totalVolume": 89450123890.12,
    "bitcoinDominance": 56.78,
    "ethereumDominance": 14.32,
    "activeCryptocurrencies": 15420
  }
}
```

---

## 🛑 Standard Error Handling Responses

The backend utilizes centralized error handling middleware to provide consistent JSON responses across all error scenarios:

### 1. 404 Route Not Found
Triggered when requesting a non-existent route or invalid HTTP method.

**Status Code**: `404 Not Found`
```json
{
  "success": false,
  "message": "Route not found - /api/invalid_route"
}
```

### 2. 429 Too Many Requests (CoinGecko Rate Limit) / 500 Internal Server Error
Triggered when upstream CoinGecko rate limits are exceeded or unhandled errors occur.

**Status Code**: `429 Too Many Requests` / `500 Internal Server Error`
```json
{
  "success": false,
  "message": "You've exceeded the Rate Limit. Please visit https://www.coingecko.com/en/api/pricing to subscribe to our API plans for higher rate limits."
}
```

---

## ⚙️ Environment Configuration

The backend reads configuration from `.env` in the `backend/` directory:

| Environment Variable | Required | Default Value | Description |
|----------------------|----------|---------------|-------------|
| `PORT` | Optional | `5000` | Port on which the Express server listens. |
| `COINGECKO_BASE_URL` | Optional | `https://api.coingecko.com/api/v3` | CoinGecko API base URL. |
| `COINGECKO_API_KEY` | Optional | `""` | Optional CoinGecko Demo API Key (sent via `x-cg-demo-api-key` header). |
