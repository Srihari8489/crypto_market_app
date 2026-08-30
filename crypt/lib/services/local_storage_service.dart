import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _watchlistKey = 'watchlist_coin_ids';

  // Get saved coin IDs
  Future<List<String>> getWatchlistIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_watchlistKey) ?? [];
  }

  // Save full list of coin IDs
  Future<void> saveWatchlistIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_watchlistKey, ids);
  }

  // Add a coin ID
  Future<List<String>> addCoinId(String coinId) async {
    final ids = await getWatchlistIds();
    if (!ids.contains(coinId)) {
      ids.add(coinId);
      await saveWatchlistIds(ids);
    }
    return ids;
  }

  // Remove a coin ID
  Future<List<String>> removeCoinId(String coinId) async {
    final ids = await getWatchlistIds();
    ids.remove(coinId);
    await saveWatchlistIds(ids);
    return ids;
  }
}
