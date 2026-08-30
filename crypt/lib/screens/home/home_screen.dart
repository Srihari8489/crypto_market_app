import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/coin_provider.dart';
import '../../providers/market_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../../widgets/coin_card.dart';
import '../../widgets/error_message_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/market_summary_card.dart';
import '../coin_detail/coin_detail_screen.dart';
import '../watchlist/watchlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final coinProvider = context.read<CoinProvider>();
      final marketProvider = context.read<MarketProvider>();
      final watchlistProvider = context.read<WatchlistProvider>();

      coinProvider.loadCoins();
      marketProvider.loadMarketData();
      watchlistProvider.loadWatchlist();
    });

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<CoinProvider>().searchCoins(val);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<CoinProvider>().loadMoreCoins();
    }
  }

  Future<void> _onRefresh() async {
    await Future.wait([
      context.read<CoinProvider>().loadCoins(isRefresh: true),
      context.read<MarketProvider>().loadMarketData(),
    ]);
  }

  void _showSortDialog() {
    final provider = context.read<CoinProvider>();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(
                    'Sort Cryptocurrencies',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                const Divider(),
                _buildSortOption(
                  'Market Cap Rank (Low to High)',
                  'marketCapRank',
                  'asc',
                  provider,
                ),
                _buildSortOption(
                  'Price (High to Low)',
                  'price',
                  'desc',
                  provider,
                ),
                _buildSortOption(
                  'Price (Low to High)',
                  'price',
                  'asc',
                  provider,
                ),
                _buildSortOption(
                  '24h Change (Top Gainers)',
                  'change24h',
                  'desc',
                  provider,
                ),
                _buildSortOption(
                  '24h Change (Top Losers)',
                  'change24h',
                  'asc',
                  provider,
                ),
                _buildSortOption(
                  '24h Volume (High to Low)',
                  'volume',
                  'desc',
                  provider,
                ),
                _buildSortOption('Name (A to Z)', 'name', 'asc', provider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortOption(
    String title,
    String sort,
    String order,
    CoinProvider provider,
  ) {
    final isSelected =
        provider.selectedSort == sort && provider.selectedOrder == order;

    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
          color: isSelected ? const Color(0xFF10B981) : const Color(0xFF1E293B),
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981))
          : null,
      onTap: () {
        provider.setSort(sort, order);
        Navigator.pop(context);
      },
    );
  }

  void _showFilterDialog() {
    final provider = context.read<CoinProvider>();
    final minController = TextEditingController(
      text: provider.minPrice != null ? provider.minPrice.toString() : '',
    );
    final maxController = TextEditingController(
      text: provider.maxPrice != null ? provider.maxPrice.toString() : '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Filter by Price (${provider.currencySymbol})',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: minController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Minimum Price',
                  prefixText: '${provider.currencySymbol} ',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: maxController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Maximum Price',
                  prefixText: '${provider.currencySymbol} ',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                provider.setPriceFilter(null, null);
                Navigator.pop(context);
              },
              child: const Text('Reset'),
            ),
            ElevatedButton(
              onPressed: () {
                final min = double.tryParse(minController.text.trim());
                final max = double.tryParse(maxController.text.trim());
                provider.setPriceFilter(min, max);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
              ),
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
  }

  void _showCurrencyPicker() {
    final coinProvider = context.read<CoinProvider>();
    final marketProvider = context.read<MarketProvider>();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final activeCurrency = coinProvider.selectedCurrency.toLowerCase();

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Select Currency',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Text(
                  'Choose display currency for market stats, coins, and charts.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 16),
                _buildCurrencyOption(
                  code: 'inr',
                  symbol: '₹',
                  name: 'Indian Rupee',
                  isSelected: activeCurrency == 'inr',
                  onSelect: () {
                    coinProvider.changeCurrency('inr');
                    marketProvider.loadMarketData(currency: 'inr');
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 10),
                _buildCurrencyOption(
                  code: 'usd',
                  symbol: '\$',
                  name: 'US Dollar',
                  isSelected: activeCurrency == 'usd',
                  onSelect: () {
                    coinProvider.changeCurrency('usd');
                    marketProvider.loadMarketData(currency: 'usd');
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 10),
                _buildCurrencyOption(
                  code: 'eur',
                  symbol: '€',
                  name: 'Euro',
                  isSelected: activeCurrency == 'eur',
                  onSelect: () {
                    coinProvider.changeCurrency('eur');
                    marketProvider.loadMarketData(currency: 'eur');
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCurrencyOption({
    required String code,
    required String symbol,
    required String name,
    required bool isSelected,
    required VoidCallback onSelect,
  }) {
    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFECFDF5) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF10B981)
                    : const Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: Text(
                symbol,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : const Color(0xFF334155),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    code.toUpperCase(),
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? const Color(0xFF065F46)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 12,
                      color: isSelected
                          ? const Color(0xFF047857)
                          : const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF10B981),
                size: 22,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coinProvider = context.watch<CoinProvider>();
    final marketProvider = context.watch<MarketProvider>();
    final watchlistProvider = context.watch<WatchlistProvider>();

    final hasActivePriceFilter =
        coinProvider.minPrice != null || coinProvider.maxPrice != null;
    final watchlistCount = watchlistProvider.watchlistIds.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Crypto Market',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
            letterSpacing: 0.3,
          ),
        ),
        elevation: 0,
        actions: [
          // Currency Selector Pill (INR / USD / EUR)
          InkWell(
            onTap: _showCurrencyPicker,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${coinProvider.currencySymbol} ${coinProvider.selectedCurrency.toUpperCase()}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF475569),
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Watchlist Button with Count Badge
          IconButton(
            icon: Badge(
              isLabelVisible: watchlistCount > 0,
              label: Text('$watchlistCount'),
              backgroundColor: const Color(0xFF10B981),
              child: const Icon(
                Icons.bookmark_rounded,
                color: Color(0xFF475569),
              ),
            ),
            tooltip: 'Watchlist',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WatchlistScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            color: const Color(0xFF10B981),
            onRefresh: _onRefresh,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Global market stats
                if (marketProvider.marketData != null)
                  SliverToBoxAdapter(
                    child: MarketSummaryCard(
                      marketData: marketProvider.marketData!,
                      currencySymbol: coinProvider.currencySymbol,
                    ),
                  )
                else if (marketProvider.isLoading)
                  const SliverToBoxAdapter(child: MarketSummarySkeleton()),

                // Search and filter options
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 6.0,
                    ),
                    child: Column(
                      children: [
                        // Search box
                        TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'Search coins (e.g. Bitcoin, BTC)...',
                            hintStyle: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF94A3B8),
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: Color(0xFF64748B),
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: Color(0xFF64748B),
                                    ),
                                    onPressed: () {
                                      _debounceTimer?.cancel();
                                      _searchController.clear();
                                      coinProvider.searchCoins('');
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E8F0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF10B981),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Sort and filter buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _showSortDialog,
                                icon: const Icon(
                                  Icons.swap_vert_rounded,
                                  size: 18,
                                  color: Color(0xFF475569),
                                ),
                                label: const Text(
                                  'Sort',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _showFilterDialog,
                                icon: Icon(
                                  Icons.filter_list_rounded,
                                  size: 18,
                                  color: hasActivePriceFilter
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFF475569),
                                ),
                                label: Text(
                                  hasActivePriceFilter
                                      ? 'Price Filter (Active)'
                                      : 'Price Filter',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: hasActivePriceFilter
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFF334155),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: hasActivePriceFilter
                                      ? const Color(0xFFECFDF5)
                                      : Colors.white,
                                  side: BorderSide(
                                    color: hasActivePriceFilter
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFFE2E8F0),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Coin list
                if (coinProvider.isLoading)
                  const SliverFillRemaining(child: LoadingWidget(itemCount: 8))
                else if (coinProvider.errorMessage.isNotEmpty &&
                    coinProvider.coins.isEmpty)
                  SliverFillRemaining(
                    child: ErrorMessageWidget(
                      message: coinProvider.errorMessage,
                      onRetry: () => coinProvider.loadCoins(),
                    ),
                  )
                else if (coinProvider.coins.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'No cryptocurrencies found',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index == coinProvider.coins.length) {
                          return coinProvider.hasMore
                              ? const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.0),
                                  child: CoinCardSkeleton(),
                                )
                              : const SizedBox.shrink();
                        }

                        final coin = coinProvider.coins[index];
                        return CoinCard(
                          coin: coin,
                          currencySymbol: coinProvider.currencySymbol,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CoinDetailScreen(
                                  coinId: coin.id,
                                  initialCoin: coin,
                                  currency: coinProvider.selectedCurrency,
                                  currencySymbol: coinProvider.currencySymbol,
                                ),
                              ),
                            );
                          },
                        );
                      },
                      childCount:
                          coinProvider.coins.length +
                          (coinProvider.hasMore ? 1 : 0),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
