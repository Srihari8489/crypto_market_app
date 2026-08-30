import 'package:flutter/material.dart';
import '../models/coin_model.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class WatchlistProvider extends ChangeNotifier {
  final LocalStorageService _localStorageService = LocalStorageService();
  final ApiService _apiService = ApiService();

  List<String> watchlistIds = [];
  List<CoinModel> watchlistCoins = [];
  bool isLoading = false;
  String errorMessage = '';

  // Initialize and load watchlist
  Future<void> loadWatchlist({List<CoinModel>? availableCoins}) async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      watchlistIds = await _localStorageService.getWatchlistIds();

      if (watchlistIds.isEmpty) {
        watchlistCoins = [];
      } else {
        // If we have available coins from home screen, filter from them first
        if (availableCoins != null && availableCoins.isNotEmpty) {
          watchlistCoins = availableCoins
              .where((c) => watchlistIds.contains(c.id))
              .toList();
        }

        // If some coins are missing or we need fresh data, fetch from backend
        if (watchlistCoins.length != watchlistIds.length) {
          final allCoins = await _apiService.getCoins(limit: 100);
          watchlistCoins =
              allCoins.where((c) => watchlistIds.contains(c.id)).toList();
        }
      }
    } catch (e) {
      errorMessage = 'Failed to load watchlist';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Check if a coin is in watchlist
  bool isWatchlisted(String coinId) {
    return watchlistIds.contains(coinId);
  }

  // Toggle coin in watchlist
  Future<void> toggleWatchlist(String coinId, [CoinModel? coin]) async {
    if (isWatchlisted(coinId)) {
      await removeFromWatchlist(coinId);
    } else {
      await addToWatchlist(coinId, coin);
    }
  }

  // Add coin to watchlist
  Future<void> addToWatchlist(String coinId, [CoinModel? coin]) async {
    if (!watchlistIds.contains(coinId)) {
      watchlistIds = await _localStorageService.addCoinId(coinId);
      if (coin != null) {
        watchlistCoins.removeWhere((c) => c.id == coinId);
        watchlistCoins.add(coin);
      }
      notifyListeners();
    }
  }

  // Remove coin from watchlist
  Future<void> removeFromWatchlist(String coinId) async {
    if (watchlistIds.contains(coinId)) {
      watchlistIds = await _localStorageService.removeCoinId(coinId);
      watchlistCoins.removeWhere((coin) => coin.id == coinId);
      notifyListeners();
    }
  }
}
