import 'package:flutter/material.dart';

class SkeletonBox extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;
  final Color? baseColor;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 8,
    this.baseColor,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.baseColor ?? Colors.grey.shade300;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(widget.borderRadius),
            ),
          ),
        );
      },
    );
  }
}

// 1. Skeleton for CoinCard
class CoinCardSkeleton extends StatelessWidget {
  const CoinCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12.0),
        child: Row(
          children: [
            SkeletonBox(width: 22, height: 16, borderRadius: 4),
            SizedBox(width: 10),
            SkeletonBox(width: 38, height: 38, borderRadius: 19),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 110, height: 16, borderRadius: 4),
                  SizedBox(height: 6),
                  SkeletonBox(width: 50, height: 12, borderRadius: 4),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SkeletonBox(width: 75, height: 16, borderRadius: 4),
                SizedBox(height: 6),
                SkeletonBox(width: 50, height: 14, borderRadius: 4),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// 2. Skeleton for Market Summary Card
class MarketSummarySkeleton extends StatelessWidget {
  const MarketSummarySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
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
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              SkeletonBox(
                width: 180,
                height: 18,
                borderRadius: 4,
              ),
              SkeletonBox(
                width: 50,
                height: 20,
                borderRadius: 10,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: const [
              Expanded(
                child: SkeletonBox(
                  height: 64,
                  borderRadius: 12,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: SkeletonBox(
                  height: 64,
                  borderRadius: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const SkeletonBox(
            width: double.infinity,
            height: 38,
            borderRadius: 12,
          ),
        ],
      ),
    );
  }
}

// 3. Skeleton for Coin Detail Screen
class CoinDetailSkeleton extends StatelessWidget {
  const CoinDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card Skeleton
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Row(
              children: [
                SkeletonBox(width: 54, height: 54, borderRadius: 27),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 140, height: 20, borderRadius: 4),
                      SizedBox(height: 8),
                      SkeletonBox(width: 60, height: 14, borderRadius: 4),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SkeletonBox(width: 90, height: 20, borderRadius: 4),
                    SizedBox(height: 8),
                    SkeletonBox(width: 60, height: 16, borderRadius: 4),
                  ],
                ),
              ],
            ),
          ),

          // Chart Skeleton
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: const Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SkeletonBox(width: 50, height: 28, borderRadius: 14),
                    SkeletonBox(width: 50, height: 28, borderRadius: 14),
                    SkeletonBox(width: 50, height: 28, borderRadius: 14),
                    SkeletonBox(width: 50, height: 28, borderRadius: 14),
                  ],
                ),
                SizedBox(height: 20),
                SkeletonBox(width: double.infinity, height: 180, borderRadius: 12),
              ],
            ),
          ),

          // Statistics Grid Skeleton
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: List.generate(
                6,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      SkeletonBox(width: 100, height: 14, borderRadius: 4),
                      SkeletonBox(width: 80, height: 14, borderRadius: 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 4. Default Skeleton List
class LoadingWidget extends StatelessWidget {
  final String? message;
  final int itemCount;

  const LoadingWidget({
    super.key,
    this.message,
    this.itemCount = 6,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: itemCount,
      itemBuilder: (context, index) => const CoinCardSkeleton(),
    );
  }
}
