class ChartDataModel {
  final int timestamp;
  final double price;

  ChartDataModel({
    required this.timestamp,
    required this.price,
  });

  factory ChartDataModel.fromJson(Map<String, dynamic> json) {
    return ChartDataModel(
      timestamp: (json['timestamp'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(timestamp);
}
