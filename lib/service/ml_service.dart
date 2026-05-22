import 'dart:math';

import '../model/borrower_model.dart';
import '../model/loan_model.dart';
import '../model/prediction_model.dart';
import '../utils/app_utils.dart';


class MLPredictionService {
  // Simulate trained model prediction
  Future<Prediction> predictDefaultRisk({
    required Borrower borrower,
    required Loan loan,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 2));

    // Extract features
    final features = _extractFeatures(borrower, loan);

    // Calculate risk score (mock implementation)
    final riskScore = _calculateRiskScore(features);

    // Calculate risk factors
    final riskFactors = _calculateRiskFactors(features);

    // Determine risk level
    final riskLevel = AppUtils.getRiskLevel(riskScore);

    return Prediction(
      loanId: loan.id ?? 0,
      borrowerId: borrower.id ?? 0,
      defaultProbability: riskScore,
      riskLevel: riskLevel,
      features: features,
      riskFactors: riskFactors,
    );
  }

  Map<String, dynamic> _extractFeatures(Borrower borrower, Loan loan) {
    return {
      'age': borrower.age,
      'gender': borrower.gender,
      'education_level': borrower.educationLevel,
      'household_size': borrower.householdSize,
      'dependents': borrower.dependents,
      'employment_type': borrower.employmentType,
      'monthly_income': borrower.monthlyIncome,
      'loan_amount': loan.amount,
      'loan_term': loan.term,
      'interest_rate': loan.interestRate,
      'loan_purpose': loan.purpose,
      'previous_loans': loan.previousLoans ?? 0,
      'previous_defaults': loan.previousDefaults ?? 0,
      'debt_to_income_ratio': _calculateDebtToIncomeRatio(loan, borrower),
      'loan_to_income_ratio': loan.amount / borrower.monthlyIncome,
      'payment_to_income_ratio': loan.monthlyPayment / borrower.monthlyIncome,
    };
  }

  double _calculateDebtToIncomeRatio(Loan loan, Borrower borrower) {
    return (loan.monthlyPayment / borrower.monthlyIncome) * 100;
  }

  double _calculateRiskScore(Map<String, dynamic> features) {
    final random = Random();
    double score = 0.0;

    // Age factor (younger = higher risk)
    final age = features['age'] as int;
    if (age < 25) {
      score += 0.15;
    } else if (age < 35) {
      score += 0.10;
    } else if (age < 45) {
      score += 0.05;
    }

    // Income factor
    final monthlyIncome = features['monthly_income'] as double;
    if (monthlyIncome < 30000) {
      score += 0.20;
    } else if (monthlyIncome < 50000) {
      score += 0.15;
    } else if (monthlyIncome < 100000) {
      score += 0.10;
    }

    // Loan amount factor
    final loanAmount = features['loan_amount'] as double;
    if (loanAmount > 500000) {
      score += 0.15;
    } else if (loanAmount > 200000) {
      score += 0.10;
    }

    // Debt to income ratio
    final debtToIncome = features['debt_to_income_ratio'] as double;
    if (debtToIncome > 50) {
      score += 0.25;
    } else if (debtToIncome > 35) {
      score += 0.15;
    } else if (debtToIncome > 25) {
      score += 0.10;
    }

    // Payment to income ratio
    final paymentToIncome = features['payment_to_income_ratio'] as double;
    if (paymentToIncome > 0.5) {
      score += 0.20;
    } else if (paymentToIncome > 0.35) {
      score += 0.12;
    }

    // Previous defaults
    final previousDefaults = features['previous_defaults'] as double;
    if (previousDefaults > 0) {
      score += 0.30;
    }

    // Education level
    final education = features['education_level'] as String;
    if (education == 'No Formal Education' || education == 'Primary') {
      score += 0.08;
    }

    // Household dependents
    final dependents = features['dependents'] as int;
    if (dependents > 4) {
      score += 0.10;
    } else if (dependents > 2) {
      score += 0.05;
    }

    // Add some randomness to simulate model variance
    score += random.nextDouble() * 0.1;

    // Ensure score is between 0 and 1
    return score.clamp(0.0, 1.0);
  }

  Map<String, double> _calculateRiskFactors(Map<String, dynamic> features) {
    final factors = <String, double>{};

    // Calculate importance scores for each feature
    final debtToIncome = features['debt_to_income_ratio'] as double;
    factors['Debt-to-Income Ratio'] = _normalizeImportance(debtToIncome / 100);

    final paymentToIncome = features['payment_to_income_ratio'] as double;
    factors['Payment-to-Income Ratio'] = _normalizeImportance(paymentToIncome);

    final previousDefaults = features['previous_defaults'] as double;
    factors['Previous Defaults'] = _normalizeImportance(previousDefaults);

    final age = features['age'] as int;
    factors['Age'] = _normalizeImportance((50 - age).abs() / 50);

    final loanAmount = features['loan_amount'] as double;
    factors['Loan Amount'] = _normalizeImportance(loanAmount / 1000000);

    final monthlyIncome = features['monthly_income'] as double;
    factors['Monthly Income'] = _normalizeImportance((100000 - monthlyIncome) / 100000);

    final term = features['loan_term'] as int;
    factors['Loan Term'] = _normalizeImportance(term / 60);

    final previousLoans = features['previous_loans'] as int;
    factors['Previous Loans'] = _normalizeImportance(previousLoans / 10);

    // Sort by importance
    final sortedEntries = factors.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Return top 5 risk factors
    return Map.fromEntries(sortedEntries.take(5));
  }

  double _normalizeImportance(double value) {
    return (value * 100).clamp(0, 100);
  }

  // Batch prediction for multiple loans
  Future<List<Prediction>> batchPredict(List<Map<String, dynamic>> loanData) async {
    final predictions = <Prediction>[];
    for (final data in loanData) {
      // Simulate processing
      await Future.delayed(const Duration(milliseconds: 500));
      // Add prediction logic here
    }
    return predictions;
  }

  // Get feature importance
  Map<String, double> getFeatureImportance() {
    return {
      'Debt-to-Income Ratio': 0.25,
      'Previous Defaults': 0.20,
      'Payment-to-Income Ratio': 0.18,
      'Monthly Income': 0.12,
      'Loan Amount': 0.10,
      'Age': 0.08,
      'Loan Term': 0.04,
      'Previous Loans': 0.03,
    };
  }

  // Calculate confidence interval
  Map<String, double> calculateConfidenceInterval(double probability) {
    final stdDev = 0.05; // Simulated standard deviation
    return {
      'lower': (probability - 1.96 * stdDev).clamp(0.0, 1.0),
      'upper': (probability + 1.96 * stdDev).clamp(0.0, 1.0),
    };
  }
}