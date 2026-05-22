class Borrower {
  final int? id;
  final String fullName;
  final int age;
  final String gender;
  final String maritalStatus;
  final String educationLevel;
  final int householdSize;
  final int dependents;
  final String employmentType;
  final double monthlyIncome;
  final String phoneNumber;
  final String address;
  final DateTime createdAt;

  Borrower({
    this.id,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.maritalStatus,
    required this.educationLevel,
    required this.householdSize,
    required this.dependents,
    required this.employmentType,
    required this.monthlyIncome,
    required this.phoneNumber,
    required this.address,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'age': age,
      'gender': gender,
      'marital_status': maritalStatus,
      'education_level': educationLevel,
      'household_size': householdSize,
      'dependents': dependents,
      'employment_type': employmentType,
      'monthly_income': monthlyIncome,
      'phone_number': phoneNumber,
      'address': address,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Borrower.fromMap(Map<String, dynamic> map) {
    return Borrower(
      id: map['id'] as int?,
      fullName: map['full_name'] as String,
      age: map['age'] as int,
      gender: map['gender'] as String,
      maritalStatus: map['marital_status'] as String,
      educationLevel: map['education_level'] as String,
      householdSize: map['household_size'] as int,
      dependents: map['dependents'] as int,
      employmentType: map['employment_type'] as String,
      monthlyIncome: map['monthly_income'] as double,
      phoneNumber: map['phone_number'] as String,
      address: map['address'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Borrower copyWith({
    int? id,
    String? fullName,
    int? age,
    String? gender,
    String? maritalStatus,
    String? educationLevel,
    int? householdSize,
    int? dependents,
    String? employmentType,
    double? monthlyIncome,
    String? phoneNumber,
    String? address,
    DateTime? createdAt,
  }) {
    return Borrower(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      educationLevel: educationLevel ?? this.educationLevel,
      householdSize: householdSize ?? this.householdSize,
      dependents: dependents ?? this.dependents,
      employmentType: employmentType ?? this.employmentType,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}