import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/coin_provider.dart';
import '../../models/chart_data_model.dart';
import '../../models/coin_detail_model.dart';
import '../../models/coin_model.dart';
import '../../providers/watchlist_provider.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_toast.dart';
import '../../widgets/error_message_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/price_chart.dart';

class CoinDetailScreen extends StatefulWidget {
  final String coinId;
  final CoinModel? initialCoin;
  final String currency;
  final String currencySymbol;

  const CoinDetailScreen({
    super.key,
    required this.coinId,
    this.initialCoin,
    this.currency = 'inr',
    this.currencySymbol = '₹',
  });

  @override
  State<CoinDetailScreen> createState() => _CoinDetailScreenState();
}

class _CoinDetailScreenState extends State<CoinDetailScreen> {
  final ApiService _apiService = ApiService();

  CoinDetailModel? _coinDetail;
  List<ChartDataModel> _chartData = [];

  bool _isLoadingDetails = true;
  bool _isLoadingChart = true;
  String _errorMessage = '';
  int _selectedDays = 7;

  String get _currentCurrency {
    try {
      return context.read<CoinProvider>().selectedCurrency;
    } catch (_) {
      return widget.currency;
    }
  }

  String get _currentCurrencySymbol {
    try {
      return context.read<CoinProvider>().currencySymbol;
    } catch (_) {
      return widget.currencySymbol;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCoinData();
  }

  Future<void> _loadCoinData() async {
    setState(() {
      _isLoadingDetails = true;
      _errorMessage = '';
    });

    try {
      final detail = await _apiService.getCoinDetails(
        widget.coinId,
        currency: _currentCurrency,
      );
      setState(() {
        _coinDetail = detail;
        _isLoadingDetails = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoadingDetails = false;
      });
    }

    _loadChartData(_selectedDays);
  }

  Future<void> _loadChartData(int days) async {
    setState(() {
      _selectedDays = days;
      _isLoadingChart = true;
    });

    try {
      final chart = await _apiService.getCoinChart(
        widget.coinId,
        days,
        currency: _currentCurrency,
      );
      setState(() {
        _chartData = chart;
        _isLoadingChart = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingChart = false;
      });
    }
  }

  String _formatCurrency(double value) {
    final sym = _currentCurrencySymbol;
    if (value >= 1e12) {
      return '$sym${(value / 1e12).toStringAsFixed(2)}T';
    } else if (value >= 1e9) {
      return '$sym${(value / 1e9).toStringAsFixed(2)}B';
    } else if (value >= 1e6) {
      return '$sym${(value / 1e6).toStringAsFixed(2)}M';
    } else if (value >= 1e3) {
      return '$sym${(value / 1e3).toStringAsFixed(2)}K';
    } else if (value >= 1) {
      return '$sym${value.toStringAsFixed(2)}';
    } else if (value >= 0.0001) {
      return '$sym${value.toStringAsFixed(4)}';
    } else {
      return '$sym${value.toStringAsFixed(6)}';
    }
  }

  String _formatSupply(double value) {
    if (value <= 0) return 'N/A';
    if (value >= 1e9) {
      return '${(value / 1e9).toStringAsFixed(2)}B';
    } else if (value >= 1e6) {
      return '${(value / 1e6).toStringAsFixed(2)}M';
    } else if (value >= 1e3) {
      return '${(value / 1e3).toStringAsFixed(2)}K';
    }
    return value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final watchlistProvider = context.watch<WatchlistProvider>();
    final isSaved = watchlistProvider.isWatchlisted(widget.coinId);

    final title =
        _coinDetail?.name ?? widget.initialCoin?.name ?? 'Coin Details';

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              isSaved ? Icons.bookmark : Icons.bookmark_border,
              color: isSaved ? Colors.amber : null,
            ),
            tooltip: isSaved ? 'Remove from Watchlist' : 'Add to Watchlist',
            onPressed: () {
              watchlistProvider.toggleWatchlist(
                widget.coinId,
                widget.initialCoin,
              );
              if (isSaved) {
                AppToast.showDanger(context, '$title removed from watchlist');
              } else {
                AppToast.showSuccess(context, '$title added to watchlist');
              }
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: _isLoadingDetails
              ? const CoinDetailSkeleton()
              : _errorMessage.isNotEmpty && _coinDetail == null
              ? ErrorMessageWidget(
                  message: _errorMessage,
                  onRetry: _loadCoinData,
                )
              : _buildCoinDetailsContent(),
        ),
      ),
    );
  }

  Widget _buildCoinDetailsContent() {
    final detail = _coinDetail!;
    final isPositive = detail.priceChangePercentage24h >= 0;
    final changeColor = isPositive
        ? const Color(0xFF059669)
        : const Color(0xFFDC2626);
    final changeBgColor = isPositive
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFEF2F2);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Summary Card
          Container(
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Coin Avatar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Container(
                        width: 50,
                        height: 50,
                        color: const Color(0xFFF8FAFC),
                        child: Image.network(
                          detail.image,
                          width: 50,
                          height: 50,
                          errorBuilder: (context, error, stackTrace) =>
                              CircleAvatar(
                                radius: 25,
                                child: Text(detail.symbol),
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Coin Name & Symbol
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  detail.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '#${detail.marketCapRank}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            detail.symbol,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Price and 24h Change
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formatCurrency(detail.currentPrice),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: changeBgColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${isPositive ? '+' : ''}${detail.priceChangePercentage24h.toStringAsFixed(2)}%',
                            style: TextStyle(
                              color: changeColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 12),

                // 24h Range Bar
                Row(
                  children: [
                    Text(
                      '24h Low: ${_formatCurrency(detail.low24h)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '24h High: ${_formatCurrency(detail.high24h)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Price Chart
          PriceChart(
            chartData: _chartData,
            isLoading: _isLoadingChart,
            selectedDays: _selectedDays,
            onDaysChanged: (days) => _loadChartData(days),
            currencySymbol: _currentCurrencySymbol,
          ),

          // Market Statistics Header
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text(
              'Market Statistics',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
                letterSpacing: 0.2,
              ),
            ),
          ),

          // Responsive Statistics Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 550;

                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: isWide ? 2.1 : 1.75,
                  children: [
                    _buildStatCard(
                      'Market Cap',
                      _formatCurrency(detail.marketCap),
                      Icons.pie_chart_outline_rounded,
                      const Color(0xFF0284C7),
                    ),
                    _buildStatCard(
                      '24h Volume',
                      _formatCurrency(detail.totalVolume),
                      Icons.swap_horiz_rounded,
                      const Color(0xFF7C3AED),
                    ),
                    _buildStatCard(
                      'All-Time High (ATH)',
                      _formatCurrency(detail.ath),
                      Icons.arrow_circle_up_rounded,
                      const Color(0xFF059669),
                    ),
                    _buildStatCard(
                      'All-Time Low (ATL)',
                      _formatCurrency(detail.atl),
                      Icons.arrow_circle_down_rounded,
                      const Color(0xFFDC2626),
                    ),
                    _buildStatCard(
                      'Circulating Supply',
                      '${_formatSupply(detail.circulatingSupply)} ${detail.symbol}',
                      Icons.donut_large_rounded,
                      const Color(0xFFD97706),
                    ),
                    _buildStatCard(
                      'Total Supply',
                      '${_formatSupply(detail.totalSupply)} ${detail.symbol}',
                      Icons.layers_outlined,
                      const Color(0xFF475569),
                    ),
                  ],
                );
              },
            ),
          ),

          // Description Section
          if (detail.description.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'About',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                  letterSpacing: 0.2,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                detail.description,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.6,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14.5,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}
