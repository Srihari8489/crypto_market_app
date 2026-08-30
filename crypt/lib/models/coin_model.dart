class CoinModel {
  final String id;
  final String name;
  final String symbol;
  final String image;
  final double currentPrice;
  final double marketCap;
  final int marketCapRank;
  final double totalVolume;
  final double priceChange24h;
  final double priceChangePercentage24h;
  final double circulatingSupply;
  final double totalSupply;
  final double maxSupply;
  final String lastUpdated;

  CoinModel({
    required this.id,
    required this.name,
    required this.symbol,
    required this.image,
    required this.currentPrice,
    required this.marketCap,
    required this.marketCapRank,
    required this.totalVolume,
    required this.priceChange24h,
    required this.priceChangePercentage24h,
    required this.circulatingSupply,
    required this.totalSupply,
    required this.maxSupply,
    required this.lastUpdated,
  });

  factory CoinModel.fromJson(Map<String, dynamic> json) {
    return CoinModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      symbol: (json['symbol'] ?? '').toString().toUpperCase(),
      image: json['image'] ?? '',
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      marketCap: (json['marketCap'] as num?)?.toDouble() ?? 0.0,
      marketCapRank: (json['marketCapRank'] as num?)?.toInt() ?? 0,
      totalVolume: (json['totalVolume'] as num?)?.toDouble() ?? 0.0,
      priceChange24h: (json['priceChange24h'] as num?)?.toDouble() ?? 0.0,
      priceChangePercentage24h:
          (json['priceChangePercentage24h'] as num?)?.toDouble() ?? 0.0,
      circulatingSupply:
          (json['circulatingSupply'] as num?)?.toDouble() ?? 0.0,
      totalSupply: (json['totalSupply'] as num?)?.toDouble() ?? 0.0,
      maxSupply: (json['maxSupply'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: json['lastUpdated'] ?? '',
    );
  }
}
