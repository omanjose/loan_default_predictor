import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:loan_default_predictor/controller/home_controller.dart';
import 'package:loan_default_predictor/screens/prediction_result_screen.dart';

import '../controller/borrower_controller.dart';
import '../controller/loan_controller.dart';
import '../controller/predictor_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_utils.dart';
import '../widgets/custome_btn.dart';


class PredictionFormScreen extends StatefulWidget {
  const PredictionFormScreen({super.key});

  @override
  State<PredictionFormScreen> createState() => _PredictionFormScreenState();
}

class _PredictionFormScreenState extends State<PredictionFormScreen> {
  final _predictionController = Get.put(PredictionController());
  final _homeController = Get.put(HomeController());
  final _loanController = Get.put(LoanController());
  final _borrowerController = Get.put(BorrowerController());

  int? _selectedLoanId;
  int? _selectedBorrowerId;

  Future<void> _handlePredict() async {
    if (_selectedLoanId == null || _selectedBorrowerId == null) {
      AppUtils.showError('Please select both a borrower and a loan');
      return;
    }

    final loan = _loanController.loans.firstWhereOrNull((l) => l.id == _selectedLoanId);
    final borrower = _borrowerController.borrowers.firstWhereOrNull((b) => b.id == _selectedBorrowerId);

    if (loan == null || borrower == null) {
      AppUtils.showError('Selected loan or borrower not found');
      return;
    }

    final prediction = await _predictionController.predictDefaultRisk(
      borrower: borrower,
      loan: loan,
    );

    if (prediction != null) {
      _homeController.loadDashboardData();
      Get.off(() => const PredictionResultScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Prediction'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.analytics,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Predict Default Risk',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Select a borrower and loan to analyze default risk',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Obx(() {
              if (_borrowerController.borrowers.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.warning, color: AppColors.warning, size: 32),
                      SizedBox(height: 8),
                      Text(
                        'No borrowers available',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Please add a borrower first',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Borrower',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonFormField<int>(
                      value: _selectedBorrowerId,
                      hint: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('Choose a borrower'),
                      ),
                      items: _borrowerController.borrowers.map((borrower) {
                        return DropdownMenuItem<int>(
                          value: borrower.id,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: FittedBox(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    borrower.fullName,
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    '${borrower.age} yrs • ${borrower.employmentType}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedBorrowerId = value;
                          // Filter loans for this borrower
                          _selectedLoanId = null;
                        });
                      },
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 24),
            Obx(() {
              if (_loanController.loans.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.warning, color: AppColors.warning, size: 32),
                      SizedBox(height: 8),
                      Text(
                        'No loans available',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Please create a loan first',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final availableLoans = _selectedBorrowerId != null
                  ? _loanController.loans.where((l) => l.borrowerId == _selectedBorrowerId).toList()
                  : _loanController.loans;

              if (_selectedBorrowerId != null && availableLoans.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'No loans found for selected borrower',
                    style: TextStyle(color: AppColors.info),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Loan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonFormField<int>(
                      value: _selectedLoanId,
                      hint: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('Choose a loan'),
                      ),
                      items: availableLoans.map((loan) {
                        return DropdownMenuItem<int>(
                          value: loan.id,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: FittedBox(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Loan #${loan.id} - ${AppUtils.formatCurrency(loan.amount)}',
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  Text(
                                    '${loan.term} months • ${loan.purpose}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedLoanId = value),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 32),
            Obx(() => CustomButton(
              text: 'Analyze Risk',
              onPressed: _handlePredict,
              isLoading: _predictionController.isPredicting.value,
              icon: Icons.analytics,
            )),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.info),
                  const SizedBox(width: 12),
                  Expanded(
                    child: const Text(
                      'The prediction model analyzes multiple factors including income, loan amount, and borrower history to assess default risk.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}