require("dotenv").config();
const express = require("express");
const cors = require("cors");

const cryptoRoutes = require("./routes/cryptoRoutes");
const marketRoutes = require("./routes/marketRoutes");
const { notFound, errorHandler } = require("./middleware/errorMiddleware");

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

// Request logger middleware: logs every incoming API call with timestamp & response time
app.use((req, res, next) => {
  const startTime = Date.now();
  const timestamp = new Date().toLocaleTimeString();

  console.log(`\x1b[36m[${timestamp}]\x1b[0m \x1b[33m${req.method}\x1b[0m ${req.originalUrl}`);

  res.on("finish", () => {
    const duration = Date.now() - startTime;
    const statusColor =
      res.statusCode >= 500
        ? "\x1b[31m" // Red
        : res.statusCode >= 400
        ? "\x1b[33m" // Yellow
        : "\x1b[32m"; // Green
    console.log(
      `\x1b[36m[${timestamp}]\x1b[0m \x1b[33m${req.method}\x1b[0m ${req.originalUrl} -> ${statusColor}${res.statusCode}\x1b[0m (${duration}ms)`
    );
  });

  next();
});

app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "Crypto Market API is running"
  });
});

app.use("/api/coins", cryptoRoutes);
app.use("/api/market", marketRoutes);

app.use(notFound);
app.use(errorHandler);

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});
