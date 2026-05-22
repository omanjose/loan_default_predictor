import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loan_default_predictor/screens/prediction_form_screen.dart';
import 'package:loan_default_predictor/screens/prediction_result_screen.dart';

import '../controller/predictor_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_utils.dart';

class PredictionsListScreen extends StatelessWidget {
  const PredictionsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PredictionController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Predictions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Get.to(() => const PredictionFormScreen()),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.predictions.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.predictions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.analytics_outlined,
                  size: 64,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 16),
                const Text(
                  'No predictions yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create a prediction to assess loan default risk',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textTertiary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Get.to(() => const PredictionFormScreen()),
                  icon: const Icon(Icons.add),
                  label: const Text('New Prediction'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadPredictions(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.predictions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final prediction = controller.predictions[index];
              final color = AppUtils.getRiskColor(prediction.defaultProbability);

              return Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: InkWell(
                  onTap: () {
                    controller.selectPrediction(prediction);
                    Get.to(() => const PredictionResultScreen());
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                AppUtils.formatPercentage(prediction.defaultProbability),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Icon(
                                _getRiskIcon(prediction.defaultProbability),
                                size: 16,
                                color: color,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prediction.riskLevel,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Loan #${prediction.loanId}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppUtils.formatDate(prediction.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'ID: ${prediction.id}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: color,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.textTertiary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const PredictionFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('New Prediction'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  IconData _getRiskIcon(double probability) {
    if (probability < 0.3) {
      return Icons.check_circle;
    } else if (probability < 0.5) {
      return Icons.warning;
    } else if (probability < 0.7) {
      return Icons.error;
    } else {
      return Icons.dangerous;
    }
  }
}