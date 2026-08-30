import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/coin_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../../widgets/coin_card.dart';
import '../../widgets/custom_toast.dart';
import '../../widgets/error_message_widget.dart';
import '../../widgets/loading_widget.dart';
import '../coin_detail/coin_detail_screen.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<WatchlistProvider>().loadWatchlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    final watchlistProvider = context.watch<WatchlistProvider>();
    final coinProvider = context.watch<CoinProvider>();
    final currencySymbol = coinProvider.currencySymbol;
    final selectedCurrency = coinProvider.selectedCurrency;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Watchlist',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        elevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: RefreshIndicator(
            color: const Color(0xFF10B981),
            onRefresh: () => watchlistProvider.loadWatchlist(),
            child: watchlistProvider.isLoading
                ? const LoadingWidget(itemCount: 5)
                : watchlistProvider.errorMessage.isNotEmpty
                    ? ErrorMessageWidget(
                        message: watchlistProvider.errorMessage,
                        onRetry: () => watchlistProvider.loadWatchlist(),
                      )
                    : watchlistProvider.watchlistCoins.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Icon(
                                      Icons.bookmark_outline_rounded,
                                      size: 38,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Your watchlist is empty',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Bookmark coins from the home screen or detail pages to monitor them here.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Swipe Info Banner
                              Padding(
                                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                                child: Row(
                                  children: const [
                                    Icon(
                                      Icons.swipe_left_rounded,
                                      size: 16,
                                      color: Color(0xFF64748B),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Swipe left on any coin to remove from watchlist',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Saved Coins List
                              Expanded(
                                child: ListView.builder(
                                  itemCount:
                                      watchlistProvider.watchlistCoins.length,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  itemBuilder: (context, index) {
                                    final coin =
                                        watchlistProvider.watchlistCoins[index];
                                    final isPositive =
                                        coin.priceChangePercentage24h >= 0;
                                    final changeColor = isPositive
                                        ? const Color(0xFF059669)
                                        : const Color(0xFFDC2626);
                                    final changeBgColor = isPositive
                                        ? const Color(0xFFECFDF5)
                                        : const Color(0xFFFEF2F2);

                                    return Dismissible(
                                      key: Key(coin.id),
                                      direction: DismissDirection.endToStart,
                                      background: Container(
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 5,
                                        ),
                                        padding:
                                            const EdgeInsets.only(right: 20.0),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF4444),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        alignment: Alignment.centerRight,
                                        child: const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Icon(
                                              Icons.arrow_back_rounded,
                                              color: Colors.white,
                                              size: 16,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Swipe to Remove',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 12.5,
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            Icon(
                                              Icons.delete_outline_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ],
                                        ),
                                      ),
                                      onDismissed: (_) {
                                        watchlistProvider
                                            .removeFromWatchlist(coin.id);
                                        AppToast.showDanger(
                                          context,
                                          '${coin.name} removed from watchlist',
                                        );
                                      },
                                      child: CoinCard(
                                        coin: coin,
                                        currencySymbol: currencySymbol,
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  CoinDetailScreen(
                                                coinId: coin.id,
                                                initialCoin: coin,
                                                currency: selectedCurrency,
                                                currencySymbol: currencySymbol,
                                              ),
                                            ),
                                          );
                                        },
                                        trailing: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              '$currencySymbol${coin.currentPrice.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF0F172A),
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: changeBgColor,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isPositive
                                                        ? Icons.arrow_drop_up_rounded
                                                        : Icons.arrow_drop_down_rounded,
                                                    color: changeColor,
                                                    size: 16,
                                                  ),
                                                  Text(
                                                    '${coin.priceChangePercentage24h.abs().toStringAsFixed(2)}%',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: changeColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            const Text(
                                              '← Swipe to remove',
                                              style: TextStyle(
                                                fontSize: 9.5,
                                                color: Color(0xFF94A3B8),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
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
