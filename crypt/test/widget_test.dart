import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crypt/models/coin_model.dart';
import 'package:crypt/models/coin_detail_model.dart';
import 'package:crypt/models/chart_data_model.dart';
import 'package:crypt/models/global_market_model.dart';
import 'package:crypt/providers/coin_provider.dart';
import 'package:crypt/widgets/coin_card.dart';
import 'package:crypt/widgets/loading_widget.dart';
import 'package:crypt/widgets/error_message_widget.dart';
import 'package:crypt/widgets/market_summary_card.dart';
import 'package:crypt/widgets/custom_toast.dart';

void main() {
  group('Models JSON Serialization Tests', () {
    test('CoinModel parses accurately from backend response json', () {
      final json = {
        'id': 'bitcoin',
        'name': 'Bitcoin',
        'symbol': 'btc',
        'image': 'https://coin-images.coingecko.com/bitcoin.png',
        'currentPrice': 7500000.5,
        'marketCap': 147800000000000.0,
        'marketCapRank': 1,
        'totalVolume': 3500000000000.0,
        'priceChange24h': -45000.0,
        'priceChangePercentage24h': -0.65,
        'circulatingSupply': 19800000.0,
        'totalSupply': 19800000.0,
        'maxSupply': 21000000.0,
        'lastUpdated': '2026-08-30T04:45:00.000Z'
      };

      final coin = CoinModel.fromJson(json);

      expect(coin.id, 'bitcoin');
      expect(coin.name, 'Bitcoin');
      expect(coin.symbol, 'BTC');
      expect(coin.currentPrice, 7500000.5);
      expect(coin.marketCapRank, 1);
      expect(coin.priceChangePercentage24h, -0.65);
    });

    test('CoinDetailModel parses accurately from backend response json', () {
      final json = {
        'id': 'ethereum',
        'name': 'Ethereum',
        'symbol': 'eth',
        'description': 'Ethereum is a decentralized blockchain platform.',
        'image': 'https://coin-images.coingecko.com/ethereum.png',
        'marketCapRank': 2,
        'currentPrice': 250000.0,
        'high24h': 260000.0,
        'low24h': 245000.0,
        'priceChange24h': 5000.0,
        'priceChangePercentage24h': 2.05,
        'priceChangePercentage7d': 5.5,
        'priceChangePercentage30d': 15.0,
        'priceChangePercentage1y': 80.0,
        'marketCap': 30000000000000.0,
        'totalVolume': 1500000000000.0,
        'circulatingSupply': 120000000.0,
        'totalSupply': 120000000.0,
        'maxSupply': 0.0,
        'ath': 350000.0,
        'atl': 30.0,
        'lastUpdated': '2026-08-30T04:45:00.000Z'
      };

      final detail = CoinDetailModel.fromJson(json);

      expect(detail.id, 'ethereum');
      expect(detail.name, 'Ethereum');
      expect(detail.symbol, 'ETH');
      expect(detail.high24h, 260000.0);
      expect(detail.low24h, 245000.0);
      expect(detail.marketCapRank, 2);
    });

    test('ChartDataModel parses timestamp and price correctly', () {
      final json = {
        'timestamp': 1724457600000,
        'price': 7450000.5,
      };

      final chart = ChartDataModel.fromJson(json);

      expect(chart.timestamp, 1724457600000);
      expect(chart.price, 7450000.5);
      expect(chart.date.millisecondsSinceEpoch, 1724457600000);
    });

    test('GlobalMarketModel parses global stats correctly', () {
      final json = {
        'totalMarketCap': 215000000000000.0,
        'totalVolume': 6500000000000.0,
        'bitcoinDominance': 56.4,
        'ethereumDominance': 14.8,
        'activeCryptocurrencies': 14250,
      };

      final market = GlobalMarketModel.fromJson(json);

      expect(market.totalMarketCap, 215000000000000.0);
      expect(market.totalVolume, 6500000000000.0);
      expect(market.bitcoinDominance, 56.4);
      expect(market.ethereumDominance, 14.8);
      expect(market.activeCryptocurrencies, 14250);
    });
  });

  group('Provider & UI Unit Tests', () {
    test('CoinProvider default state is correct', () {
      final provider = CoinProvider();

      expect(provider.coins, isEmpty);
      expect(provider.isLoading, false);
      expect(provider.currentPage, 1);
      expect(provider.selectedSort, 'marketCapRank');
      expect(provider.selectedOrder, 'asc');
      expect(provider.selectedCurrency, 'inr');
      expect(provider.currencySymbol, '₹');

      provider.changeCurrency('usd');
      expect(provider.selectedCurrency, 'usd');
      expect(provider.currencySymbol, '\$');

      provider.changeCurrency('eur');
      expect(provider.selectedCurrency, 'eur');
      expect(provider.currencySymbol, '€');
    });

    testWidgets('LoadingWidget renders skeleton placeholders',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LoadingWidget(itemCount: 4),
          ),
        ),
      );

      expect(find.byType(CoinCardSkeleton), findsNWidgets(4));
    });

    testWidgets('ErrorMessageWidget displays message and retry button',
        (WidgetTester tester) async {
      bool retried = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorMessageWidget(
              message: 'Failed to connect to backend',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('Failed to connect to backend'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      expect(retried, isTrue);
    });

    testWidgets('MarketSummaryCard renders global metrics correctly',
        (WidgetTester tester) async {
      final market = GlobalMarketModel(
        totalMarketCap: 215000000000000.0,
        totalVolume: 6500000000000.0,
        bitcoinDominance: 56.4,
        ethereumDominance: 14.8,
        activeCryptocurrencies: 14250,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarketSummaryCard(marketData: market),
          ),
        ),
      );

      expect(find.text('Global Market Statistics'), findsOneWidget);
      expect(find.text('56.4%'), findsOneWidget);
      expect(find.text('14.8%'), findsOneWidget);
      expect(find.text('14250'), findsOneWidget);
    });

    testWidgets('CoinCard displays coin details', (WidgetTester tester) async {
      final coin = CoinModel(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'BTC',
        image: '',
        currentPrice: 7500000.0,
        marketCap: 147800000000000.0,
        marketCapRank: 1,
        totalVolume: 3500000000000.0,
        priceChange24h: 1200.0,
        priceChangePercentage24h: 1.55,
        circulatingSupply: 19800000.0,
        totalSupply: 19800000.0,
        maxSupply: 21000000.0,
        lastUpdated: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoinCard(coin: coin),
          ),
        ),
      );

      expect(find.text('Bitcoin'), findsOneWidget);
      expect(find.text('BTC'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('1.55%'), findsOneWidget);
    });

    testWidgets('CoinCard displays custom currency symbol (USD)',
        (WidgetTester tester) async {
      final coin = CoinModel(
        id: 'bitcoin',
        name: 'Bitcoin',
        symbol: 'BTC',
        image: '',
        currentPrice: 85000.0,
        marketCap: 1650000000000.0,
        marketCapRank: 1,
        totalVolume: 35000000000.0,
        priceChange24h: 1200.0,
        priceChangePercentage24h: 1.55,
        circulatingSupply: 19800000.0,
        totalSupply: 19800000.0,
        maxSupply: 21000000.0,
        lastUpdated: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CoinCard(coin: coin, currencySymbol: '\$'),
          ),
        ),
      );

      expect(find.text('\$85000.00'), findsOneWidget);
    });

    testWidgets('AppToast displays styled notification banner',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  AppToast.showSuccess(
                    context,
                    'Bitcoin added to watchlist',
                  );
                },
                child: const Text('Show Toast'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Toast'));
      await tester.pump();

      expect(find.text('Bitcoin added to watchlist'), findsOneWidget);
      expect(find.text('SUCCESS'), findsOneWidget);
    });
  });
}
