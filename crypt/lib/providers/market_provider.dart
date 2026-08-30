import 'package:flutter/material.dart';
import '../models/global_market_model.dart';
import '../services/api_service.dart';

class MarketProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  GlobalMarketModel? marketData;
  bool isLoading = false;
  String errorMessage = '';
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

  // Load global market data
  Future<void> loadMarketData({String? currency}) async {
    if (currency != null) {
      selectedCurrency = currency;
    }

    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      marketData =
          await _apiService.getGlobalMarket(currency: selectedCurrency);
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
