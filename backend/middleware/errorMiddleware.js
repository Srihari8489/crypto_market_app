const notFound = (req, res, next) => {
  res.status(404).json({
    success: false,
    message: `Route not found - ${req.originalUrl}`
  });
};

const errorHandler = (err, req, res, next) => {
  const statusCode = err.response?.status || err.statusCode || 500;
  let message =
    err.response?.data?.status?.error_message ||
    err.response?.data?.error ||
    err.message ||
    "Internal Server Error";

  if (statusCode === 429) {
    message = "Rate limit exceeded from CoinGecko. Please wait a moment and try again.";
  }

  res.status(statusCode).json({
    success: false,
    message: message
  });
};

module.exports = {
  notFound,
  errorHandler
};
