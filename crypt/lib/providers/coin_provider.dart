import 'package:flutter/material.dart';
import '../models/coin_model.dart';
import '../services/api_service.dart';

class CoinProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<CoinModel> coins = [];
  bool isLoading = false;
  bool isMoreLoading = false;
  String errorMessage = '';

  int currentPage = 1;
  final int limit = 20;
  bool hasMore = true;

  String searchText = '';
  String selectedSort = 'marketCapRank';
  String selectedOrder = 'asc';
  double? minPrice;
  double? maxPrice;
  String selectedCurrency = 'inr';

  // Get currency symbol based on selected currency
  String get currencySymbol {
    switch (selectedCurrency.toLowerCase()) {
      case 'usd':
        return '\$';
      case 'eur':
        return '€';
      case 'inr':
      default:
        return '₹';
    }
  }

  // Load coins list
  Future<void> loadCoins({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      hasMore = true;
    }

    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final fetchedCoins = await _apiService.getCoins(
        currency: selectedCurrency,
        search: searchText,
        sort: selectedSort,
        order: selectedOrder,
        minPrice: minPrice,
        maxPrice: maxPrice,
        page: currentPage,
        limit: limit,
      );

      coins = fetchedCoins;
      hasMore = fetchedCoins.length >= limit;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Load next page
  Future<void> loadMoreCoins() async {
    if (isMoreLoading || !hasMore || isLoading) return;

    isMoreLoading = true;
    notifyListeners();

    try {
      final nextPage = currentPage + 1;
      final moreCoins = await _apiService.getCoins(
        currency: selectedCurrency,
        search: searchText,
        sort: selectedSort,
        order: selectedOrder,
        minPrice: minPrice,
        maxPrice: maxPrice,
        page: nextPage,
        limit: limit,
      );

      if (moreCoins.isEmpty) {
        hasMore = false;
      } else {
        currentPage = nextPage;
        coins.addAll(moreCoins);
        hasMore = moreCoins.length >= limit;
      }
    } catch (e) {
      // Keep existing list on pagination error
    } finally {
      isMoreLoading = false;
      notifyListeners();
    }
  }

  // Search coins
  void searchCoins(String query) {
    searchText = query;
    currentPage = 1;
    loadCoins();
  }

  // Set sort options
  void setSort(String sort, String order) {
    selectedSort = sort;
    selectedOrder = order;
    currentPage = 1;
    loadCoins();
  }

  // Set price filter
  void setPriceFilter(double? min, double? max) {
    minPrice = min;
    maxPrice = max;
    currentPage = 1;
    loadCoins();
  }

  // Reset filters
  void clearFilters() {
    searchText = '';
    selectedSort = 'marketCapRank';
    selectedOrder = 'asc';
    minPrice = null;
    maxPrice = null;
    currentPage = 1;
    loadCoins();
  }

  // Change currency
  void changeCurrency(String currency) {
    selectedCurrency = currency;
    currentPage = 1;
    loadCoins();
  }
}
