import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/chart_data_model.dart';

class PriceChart extends StatelessWidget {
  final List<ChartDataModel> chartData;
  final bool isLoading;
  final int selectedDays;
  final ValueChanged<int> onDaysChanged;
  final String currencySymbol;

  const PriceChart({
    super.key,
    required this.chartData,
    required this.isLoading,
    required this.selectedDays,
    required this.onDaysChanged,
    this.currencySymbol = '₹',
  });

  @override
  Widget build(BuildContext context) {
    final hasData = chartData.isNotEmpty;
    final isPriceUp = hasData && chartData.last.price >= chartData.first.price;
    final chartColor = isPriceUp ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeframe Selector Segment
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9), // Slate 100
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildTimeframeButton('1D', 1),
                _buildTimeframeButton('7D', 7),
                _buildTimeframeButton('30D', 30),
                _buildTimeframeButton('1Y', 365),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Chart Display Area
          SizedBox(
            height: 220,
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF10B981),
                    ),
                  )
                : !hasData
                    ? Center(
                        child: Text(
                          'No chart data available for this timeframe',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : LineChart(
                        _createChartData(chartColor),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeframeButton(String label, int days) {
    final isSelected = selectedDays == days;

    return Expanded(
      child: InkWell(
        onTap: () => onDaysChanged(days),
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              fontSize: 12.5,
              color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  LineChartData _createChartData(Color color) {
    final spots = chartData.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.price);
    }).toList();

    double minPrice = chartData.map((e) => e.price).reduce((a, b) => a < b ? a : b);
    double maxPrice = chartData.map((e) => e.price).reduce((a, b) => a > b ? a : b);

    final priceDelta = (maxPrice - minPrice);
    final padding = priceDelta == 0 ? 1.0 : priceDelta * 0.06;
    minPrice = (minPrice - padding).clamp(0.0, double.infinity);
    maxPrice = maxPrice + padding;

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) => FlLine(
          color: const Color(0xFFF1F5F9),
          strokeWidth: 1,
        ),
      ),
      titlesData: const FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: (chartData.length - 1).toDouble(),
      minY: minPrice,
      maxY: maxPrice,
      lineTouchData: LineTouchData(
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final index = spot.x.toInt().clamp(0, chartData.length - 1);
              final point = chartData[index];
              final dateStr =
                  '${point.date.day}/${point.date.month} ${point.date.hour}:${point.date.minute.toString().padLeft(2, '0')}';

              return LineTooltipItem(
                '$currencySymbol${spot.y.toStringAsFixed(2)}\n$dateStr',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11.5,
                  height: 1.3,
                ),
              );
            }).toList();
          },
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.2,
          color: color,
          barWidth: 2.2,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.22),
                color.withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    );
  }
}
