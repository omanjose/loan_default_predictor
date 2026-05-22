class Loan {
  final int? id;
  final int borrowerId;
  final double amount;
  final int term;
  final double interestRate;
  final String purpose;
  final DateTime disbursementDate;
  final String status;
  final int? previousLoans;
  final double? previousDefaults;
  final DateTime createdAt;

  Loan({
    this.id,
    required this.borrowerId,
    required this.amount,
    required this.term,
    required this.interestRate,
    required this.purpose,
    required this.disbursementDate,
    this.status = 'pending',
    this.previousLoans,
    this.previousDefaults,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'borrower_id': borrowerId,
      'amount': amount,
      'term': term,
      'interest_rate': interestRate,
      'purpose': purpose,
      'disbursement_date': disbursementDate.toIso8601String(),
      'status': status,
      'previous_loans': previousLoans,
      'previous_defaults': previousDefaults,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Loan.fromMap(Map<String, dynamic> map) {
    return Loan(
      id: map['id'] as int?,
      borrowerId: map['borrower_id'] as int,
      amount: map['amount'] as double,
      term: map['term'] as int,
      interestRate: map['interest_rate'] as double,
      purpose: map['purpose'] as String,
      disbursementDate: DateTime.parse(map['disbursement_date'] as String),
      status: map['status'] as String,
      previousLoans: map['previous_loans'] as int?,
      previousDefaults: map['previous_defaults'] as double?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Loan copyWith({
    int? id,
    int? borrowerId,
    double? amount,
    int? term,
    double? interestRate,
    String? purpose,
    DateTime? disbursementDate,
    String? status,
    int? previousLoans,
    double? previousDefaults,
    DateTime? createdAt,
  }) {
    return Loan(
      id: id ?? this.id,
      borrowerId: borrowerId ?? this.borrowerId,
      amount: amount ?? this.amount,
      term: term ?? this.term,
      interestRate: interestRate ?? this.interestRate,
      purpose: purpose ?? this.purpose,
      disbursementDate: disbursementDate ?? this.disbursementDate,
      status: status ?? this.status,
      previousLoans: previousLoans ?? this.previousLoans,
      previousDefaults: previousDefaults ?? this.previousDefaults,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Calculate monthly payment
  double get monthlyPayment {
    final monthlyRate = interestRate / 12 / 100;
    if (monthlyRate == 0) return amount / term;
    return amount *
        (monthlyRate * Math.pow(1 + monthlyRate, term)) /
        (Math.pow(1 + monthlyRate, term) - 1);
  }

  // Calculate total repayment
  double get totalRepayment {
    return monthlyPayment * term;
  }

  // Calculate total interest
  double get totalInterest {
    return totalRepayment - amount;
  }
}

class Math {
  static double pow(double base, int exponent) {
    double result = 1;
    for (int i = 0; i < exponent; i++) {
      result *= base;
    }
    return result;
  }
}