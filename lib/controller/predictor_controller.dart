import 'package:get/get.dart';
import 'package:loan_default_predictor/controller/home_controller.dart';

import '../model/borrower_model.dart';
import '../model/loan_model.dart';
import '../model/prediction_model.dart';
import '../repository/prediction_repository.dart';
import '../service/ml_service.dart';
import '../utils/app_utils.dart';

class PredictionController extends GetxController {
  final _predictionRepo = PredictionRepository();
  final homeController = Get.put(HomeController());
  final _mlService = MLPredictionService();

  final RxBool isLoading = false.obs;
  final RxBool isPredicting = false.obs;
  final RxList<Prediction> predictions = <Prediction>[].obs;
  final Rx<Prediction?> currentPrediction = Rx<Prediction?>(null);

  @override
  void onInit() {
    super.onInit();
    loadPredictions();
  }

  Future<void> loadPredictions() async {
    try {
      isLoading.value = true;
      predictions.value = await _predictionRepo.getAllPredictions();
      homeController.loadDashboardData();
    } catch (e) {
      AppUtils.showError('Failed to load predictions: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<Prediction?> predictDefaultRisk({
    required Borrower borrower,
    required Loan loan,
  }) async {
    try {
      isPredicting.value = true;
      AppUtils.showLoading(message: 'Analyzing loan application...');

      // Get prediction from ML service
      final prediction = await _mlService.predictDefaultRisk(
        borrower: borrower,
        loan: loan,
      );

      // Save prediction to database
      final id = await _predictionRepo.createPrediction(prediction);

      if (id > 0) {
        currentPrediction.value = prediction.copyWith(id: id);
        await loadPredictions();
        AppUtils.hideLoading();
        return currentPrediction.value;
      }

      AppUtils.hideLoading();
      return null;
    } catch (e) {
      AppUtils.hideLoading();
      AppUtils.showError('Prediction failed: $e');
      return null;
    } finally {
      isPredicting.value = false;
    }
  }

  Future<void> deletePrediction(int id) async {
    try {
      isLoading.value = true;
      await _predictionRepo.deletePrediction(id);
      await loadPredictions();
      AppUtils.showSuccess('Prediction deleted successfully');
    } catch (e) {
      AppUtils.showError('Failed to delete prediction: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void selectPrediction(Prediction prediction) {
    currentPrediction.value = prediction;
  }
}
