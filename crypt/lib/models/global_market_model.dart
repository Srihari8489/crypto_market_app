class GlobalMarketModel {
  final double totalMarketCap;
  final double totalVolume;
  final double bitcoinDominance;
  final double ethereumDominance;
  final int activeCryptocurrencies;

  GlobalMarketModel({
    required this.totalMarketCap,
    required this.totalVolume,
    required this.bitcoinDominance,
    required this.ethereumDominance,
    required this.activeCryptocurrencies,
  });

  factory GlobalMarketModel.fromJson(Map<String, dynamic> json) {
    return GlobalMarketModel(
      totalMarketCap: (json['totalMarketCap'] as num?)?.toDouble() ?? 0.0,
      totalVolume: (json['totalVolume'] as num?)?.toDouble() ?? 0.0,
      bitcoinDominance:
          (json['bitcoinDominance'] as num?)?.toDouble() ?? 0.0,
      ethereumDominance:
          (json['ethereumDominance'] as num?)?.toDouble() ?? 0.0,
      activeCryptocurrencies:
          (json['activeCryptocurrencies'] as num?)?.toInt() ?? 0,
    );
  }
}
