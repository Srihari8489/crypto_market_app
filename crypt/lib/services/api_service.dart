import 'package:dio/dio.dart';
import '../models/coin_model.dart';
import '../models/coin_detail_model.dart';
import '../models/chart_data_model.dart';
import '../models/global_market_model.dart';

class ApiService {
  // Base URL for the backend API. Change this for your local environment:
  // - Android Emulator: 'http://10.0.2.2:5000'
  // - iOS Simulator / Web / Desktop: 'http://localhost:5000'
  // - Physical Device: 'http://<YOUR_LOCAL_IP>:5000'
  static const String baseUrl = 'http://172.27.134.219:5000';

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
      },
    ),
  );

  // Get coin list with search, sort, and price filters
  Future<List<CoinModel>> getCoins({
    String currency = 'inr',
    String search = '',
    String? sort,
    String? order,
    double? minPrice,
    double? maxPrice,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {
        'currency': currency,
        'page': page,
        'limit': limit,
      };

      if (search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (sort != null && sort.isNotEmpty) {
        queryParams['sort'] = sort;
      }
      if (order != null && order.isNotEmpty) {
        queryParams['order'] = order;
      }
      if (minPrice != null) {
        queryParams['minPrice'] = minPrice;
      }
      if (maxPrice != null) {
        queryParams['maxPrice'] = maxPrice;
      }

      final response = await _dio.get(
        '/api/coins',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List list = response.data['data'] ?? [];
        return list.map((item) => CoinModel.fromJson(item)).toList();
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch coins');
      }
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Failed to load coins: $e');
    }
  }

  // Get details for a single coin
  Future<CoinDetailModel> getCoinDetails(
    String coinId, {
    String currency = 'inr',
  }) async {
    try {
      final response = await _dio.get(
        '/api/coins/$coinId',
        queryParameters: {'currency': currency},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return CoinDetailModel.fromJson(response.data['data']);
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to fetch coin details');
      }
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Failed to load coin details: $e');
    }
  }

  // Get price chart data points
  Future<List<ChartDataModel>> getCoinChart(
    String coinId,
    int days, {
    String currency = 'inr',
  }) async {
    try {
      final response = await _dio.get(
        '/api/coins/$coinId/chart',
        queryParameters: {
          'currency': currency,
          'days': days.toString(),
        },
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        final List list = response.data['data'] ?? [];
        return list.map((item) => ChartDataModel.fromJson(item)).toList();
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to fetch chart data');
      }
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Failed to load chart data: $e');
    }
  }

  // Get overall global market statistics
  Future<GlobalMarketModel> getGlobalMarket({
    String currency = 'inr',
  }) async {
    try {
      final response = await _dio.get(
        '/api/market/global',
        queryParameters: {'currency': currency},
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return GlobalMarketModel.fromJson(response.data['data']);
      } else {
        throw Exception(
            response.data['message'] ?? 'Failed to fetch market data');
      }
    } on DioException catch (e) {
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Failed to load global market data: $e');
    }
  }

  String _handleDioError(DioException error) {
    if (error.response?.statusCode == 429) {
      return error.response?.data is Map &&
              error.response?.data['message'] != null
          ? error.response?.data['message']
          : 'Rate limit reached. Please wait a few seconds before trying again.';
    }

    if (error.response?.data is Map &&
        error.response?.data['message'] != null) {
      return error.response?.data['message'];
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Please check your backend connection.';
    }

    if (error.type == DioExceptionType.connectionError) {
      return 'Could not connect to backend server. Make sure it is running.';
    }

    return error.message ?? 'An unexpected network error occurred';
  }
}
