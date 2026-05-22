import 'package:get/get.dart';

import '../model/prediction_model.dart';
import '../repository/borrower_repository.dart';
import '../repository/loan_repository.dart';
import '../repository/prediction_repository.dart';


class HomeController extends GetxController {
  final _loanRepo = LoanRepository();
  final _borrowerRepo = BorrowerRepository();
  final _predictionRepo = PredictionRepository();

  final RxBool isLoading = false.obs;
  final RxInt totalLoans = 0.obs;
  final RxInt totalBorrowers = 0.obs;
  final RxInt totalPredictions = 0.obs;
  final RxDouble totalLoanAmount = 0.0.obs;
  final RxDouble avgRiskProbability = 0.0.obs;
  final RxList<Prediction> recentPredictions = <Prediction>[].obs;
  final RxMap<String, int> riskDistribution = <String, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    try {
      isLoading.value = true;

      // Load statistics
      final loanStats = await _loanRepo.getLoansStatistics();
      final predictionStats = await _predictionRepo.getPredictionsStatistics();

      totalLoans.value = loanStats['totalLoans'] as int;
      totalLoanAmount.value = loanStats['totalAmount'] as double;
      totalBorrowers.value = await _borrowerRepo.getBorrowersCount();
      totalPredictions.value = predictionStats['totalPredictions'] as int;
      avgRiskProbability.value = predictionStats['avgProbability'] as double;

      // Load risk distribution
      riskDistribution.value = {
        'Low': predictionStats['lowRiskCount'] as int,
        'Medium': predictionStats['mediumRiskCount'] as int,
        'High': predictionStats['highRiskCount'] as int,
        'Very High': predictionStats['veryHighRiskCount'] as int,
      };

      // Load recent predictions
      recentPredictions.value = await _predictionRepo.getRecentPredictions(limit: 5);
    } catch (e) {
      print('Error loading dashboard data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() async {
    await loadDashboardData();
  }
}
