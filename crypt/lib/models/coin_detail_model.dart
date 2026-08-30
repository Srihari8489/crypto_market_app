class CoinDetailModel {
  final String id;
  final String name;
  final String symbol;
  final String description;
  final String image;
  final int marketCapRank;
  final double currentPrice;
  final double high24h;
  final double low24h;
  final double priceChange24h;
  final double priceChangePercentage24h;
  final double priceChangePercentage7d;
  final double priceChangePercentage30d;
  final double priceChangePercentage1y;
  final double marketCap;
  final double totalVolume;
  final double circulatingSupply;
  final double totalSupply;
  final double maxSupply;
  final double ath;
  final double atl;
  final String lastUpdated;

  CoinDetailModel({
    required this.id,
    required this.name,
    required this.symbol,
    required this.description,
    required this.image,
    required this.marketCapRank,
    required this.currentPrice,
    required this.high24h,
    required this.low24h,
    required this.priceChange24h,
    required this.priceChangePercentage24h,
    required this.priceChangePercentage7d,
    required this.priceChangePercentage30d,
    required this.priceChangePercentage1y,
    required this.marketCap,
    required this.totalVolume,
    required this.circulatingSupply,
    required this.totalSupply,
    required this.maxSupply,
    required this.ath,
    required this.atl,
    required this.lastUpdated,
  });

  factory CoinDetailModel.fromJson(Map<String, dynamic> json) {
    return CoinDetailModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      symbol: (json['symbol'] ?? '').toString().toUpperCase(),
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      marketCapRank: (json['marketCapRank'] as num?)?.toInt() ?? 0,
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0.0,
      high24h: (json['high24h'] as num?)?.toDouble() ?? 0.0,
      low24h: (json['low24h'] as num?)?.toDouble() ?? 0.0,
      priceChange24h: (json['priceChange24h'] as num?)?.toDouble() ?? 0.0,
      priceChangePercentage24h:
          (json['priceChangePercentage24h'] as num?)?.toDouble() ?? 0.0,
      priceChangePercentage7d:
          (json['priceChangePercentage7d'] as num?)?.toDouble() ?? 0.0,
      priceChangePercentage30d:
          (json['priceChangePercentage30d'] as num?)?.toDouble() ?? 0.0,
      priceChangePercentage1y:
          (json['priceChangePercentage1y'] as num?)?.toDouble() ?? 0.0,
      marketCap: (json['marketCap'] as num?)?.toDouble() ?? 0.0,
      totalVolume: (json['totalVolume'] as num?)?.toDouble() ?? 0.0,
      circulatingSupply:
          (json['circulatingSupply'] as num?)?.toDouble() ?? 0.0,
      totalSupply: (json['totalSupply'] as num?)?.toDouble() ?? 0.0,
      maxSupply: (json['maxSupply'] as num?)?.toDouble() ?? 0.0,
      ath: (json['ath'] as num?)?.toDouble() ?? 0.0,
      atl: (json['atl'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: json['lastUpdated'] ?? '',
    );
  }
}
