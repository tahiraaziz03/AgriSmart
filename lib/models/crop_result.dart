class CropResult {
  final String recommendedCrop;
  final double confidence;
  final List<TopCrop> top3;
  final String message;

  /// True when the model on the phone was used instead of the server.
  final bool offline;

  CropResult({
    required this.recommendedCrop,
    required this.confidence,
    required this.top3,
    required this.message,
    this.offline = false,
  });

  factory CropResult.fromJson(Map<String, dynamic> json) {
    return CropResult(
      recommendedCrop: json['recommended_crop'],
      confidence: (json['confidence'] as num).toDouble(),
      top3: (json['top_3'] as List)
          .map((e) => TopCrop.fromJson(e as Map<String, dynamic>))
          .toList(),
      message: json['message'] ?? '',
      offline: json['offline'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'recommended_crop': recommendedCrop,
        'confidence': confidence,
        'top_3': [
          for (final t in top3) {'crop': t.crop, 'confidence': t.confidence},
        ],
        'message': message,
        'offline': offline,
      };
}

class TopCrop {
  final String crop;
  final double confidence;

  TopCrop({required this.crop, required this.confidence});

  factory TopCrop.fromJson(Map<String, dynamic> json) {
    return TopCrop(
      crop: json['crop'],
      confidence: (json['confidence'] as num).toDouble(),
    );
  }
}
