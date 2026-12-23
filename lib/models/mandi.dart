class PriceEntry {
  final DateTime date;

  /// Rupees per 40 kg.
  final double price;
  const PriceEntry(this.date, this.price);
}

/// One crop's mandi prices plus the farmer's own yield and cost per acre.
class MandiCrop {
  final List<PriceEntry> prices; // oldest first
  final double yieldPerAcre; // in units of 40 kg
  final double costPerAcre;

  const MandiCrop({
    this.prices = const [],
    this.yieldPerAcre = 0,
    this.costPerAcre = 0,
  });

  factory MandiCrop.fromJson(Map<String, dynamic> json) => MandiCrop(
        prices: [
          for (final p in json['prices'] as List)
            PriceEntry(DateTime.parse(p['date'] as String),
                (p['price'] as num).toDouble()),
        ],
        yieldPerAcre: (json['yield'] as num).toDouble(),
        costPerAcre: (json['cost'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'prices': [
          for (final p in prices)
            {'date': p.date.toIso8601String(), 'price': p.price},
        ],
        'yield': yieldPerAcre,
        'cost': costPerAcre,
      };

  MandiCrop withPrice(PriceEntry entry) => MandiCrop(
        prices: [...prices, entry]..sort((a, b) => a.date.compareTo(b.date)),
        yieldPerAcre: yieldPerAcre,
        costPerAcre: costPerAcre,
      );

  MandiCrop withFarm(double yieldPerAcre, double costPerAcre) => MandiCrop(
      prices: prices, yieldPerAcre: yieldPerAcre, costPerAcre: costPerAcre);

  /// Straight-line trend through the entered prices, 30 days past the last one.
  /// Null until there are 3 prices covering at least 14 days.
  double? get forecast {
    if (prices.length < 3) return null;
    final start = prices.first.date;
    final x = [
      for (final p in prices) p.date.difference(start).inHours / 24.0,
    ];
    if (x.last < 14) return null;
    final n = prices.length;
    final meanX = x.reduce((a, b) => a + b) / n;
    final meanY = prices.fold(0.0, (sum, p) => sum + p.price) / n;
    var top = 0.0;
    var bottom = 0.0;
    for (var i = 0; i < n; i++) {
      top += (x[i] - meanX) * (prices[i].price - meanY);
      bottom += (x[i] - meanX) * (x[i] - meanX);
    }
    final value = meanY + top / bottom * (x.last + 30 - meanX);
    return value < 0 ? 0 : value;
  }

  /// Uses the forecast when there is one, otherwise the latest price.
  double? get profitPerAcre {
    if (prices.isEmpty || yieldPerAcre <= 0) return null;
    return (forecast ?? prices.last.price) * yieldPerAcre - costPerAcre;
  }
}
