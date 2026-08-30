import 'package:flutter/material.dart';
import '../models/global_market_model.dart';

class MarketSummaryCard extends StatelessWidget {
  final GlobalMarketModel marketData;
  final String currencySymbol;

  const MarketSummaryCard({
    super.key,
    required this.marketData,
    this.currencySymbol = '₹',
  });

  String _formatNumber(double num) {
    if (num >= 1e12) {
      return '$currencySymbol${(num / 1e12).toStringAsFixed(2)}T';
    } else if (num >= 1e9) {
      return '$currencySymbol${(num / 1e9).toStringAsFixed(2)}B';
    } else if (num >= 1e6) {
      return '$currencySymbol${(num / 1e6).toStringAsFixed(2)}M';
    } else if (num >= 1e3) {
      return '$currencySymbol${(num / 1e3).toStringAsFixed(2)}K';
    } else {
      return '$currencySymbol${num.toStringAsFixed(2)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0), // Slate 200
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Live Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.auto_graph_rounded,
                    color: Color(0xFF10B981),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Global Market Statistics',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.4),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 3,
                      backgroundColor: Color(0xFF10B981),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: Color(0xFF059669),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Primary Stats Cards
          Row(
            children: [
              Expanded(
                child: _buildFeaturedMetric(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: const Color(0xFF0284C7), // Blue
                  label: 'TOTAL MARKET CAP',
                  value: _formatNumber(marketData.totalMarketCap),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildFeaturedMetric(
                  icon: Icons.swap_vert_circle_outlined,
                  iconColor: const Color(0xFF7C3AED), // Purple
                  label: '24H VOLUME',
                  value: _formatNumber(marketData.totalVolume),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Dominance & Cryptos Pills
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC), // Slate 50
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDominanceItem(
                  symbol: 'BTC',
                  value: '${marketData.bitcoinDominance.toStringAsFixed(1)}%',
                  color: const Color(0xFFD97706), // Amber 600
                ),
                Container(
                  width: 1,
                  height: 20,
                  color: const Color(0xFFCBD5E1),
                ),
                _buildDominanceItem(
                  symbol: 'ETH',
                  value: '${marketData.ethereumDominance.toStringAsFixed(1)}%',
                  color: const Color(0xFF2563EB), // Blue 600
                ),
                Container(
                  width: 1,
                  height: 20,
                  color: const Color(0xFFCBD5E1),
                ),
                _buildDominanceItem(
                  symbol: 'COINS',
                  value: '${marketData.activeCryptocurrencies}',
                  color: const Color(0xFF059669), // Emerald 600
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedMetric({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC), // Slate 50
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDominanceItem({
    required String symbol,
    required String value,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$symbol: ',
          style: const TextStyle(
            color: Color(0xFF475569),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
