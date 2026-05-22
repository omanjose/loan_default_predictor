class Prediction {
  final int? id;
  final int loanId;
  final int borrowerId;
  final double defaultProbability;
  final String riskLevel;
  final Map<String, dynamic> features;
  final Map<String, double> riskFactors;
  final DateTime createdAt;

  Prediction({
    this.id,
    required this.loanId,
    required this.borrowerId,
    required this.defaultProbability,
    required this.riskLevel,
    required this.features,
    required this.riskFactors,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'loan_id': loanId,
      'borrower_id': borrowerId,
      'default_probability': defaultProbability,
      'risk_level': riskLevel,
      'features': _mapToString(features),
      'risk_factors': _mapToString(riskFactors),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Prediction.fromMap(Map<String, dynamic> map) {
    return Prediction(
      id: map['id'] as int?,
      loanId: map['loan_id'] as int,
      borrowerId: map['borrower_id'] as int,
      defaultProbability: map['default_probability'] as double,
      riskLevel: map['risk_level'] as String,
      features: _stringToMap(map['features'] as String),
      riskFactors: _stringToDoubleMap(map['risk_factors'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  static String _mapToString(Map<String, dynamic> map) {
    return map.entries.map((e) => '${e.key}:${e.value}').join(',');
  }

  static Map<String, dynamic> _stringToMap(String str) {
    if (str.isEmpty) return {};
    return Map.fromEntries(
      str.split(',').map((e) {
        final parts = e.split(':');
        return MapEntry(parts[0], parts[1]);
      }),
    );
  }

  static Map<String, double> _stringToDoubleMap(String str) {
    if (str.isEmpty) return {};
    return Map.fromEntries(
      str.split(',').map((e) {
        final parts = e.split(':');
        return MapEntry(parts[0], double.parse(parts[1]));
      }),
    );
  }

  Prediction copyWith({
    int? id,
    int? loanId,
    int? borrowerId,
    double? defaultProbability,
    String? riskLevel,
    Map<String, dynamic>? features,
    Map<String, double>? riskFactors,
    DateTime? createdAt,
  }) {
    return Prediction(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      borrowerId: borrowerId ?? this.borrowerId,
      defaultProbability: defaultProbability ?? this.defaultProbability,
      riskLevel: riskLevel ?? this.riskLevel,
      features: features ?? this.features,
      riskFactors: riskFactors ?? this.riskFactors,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}