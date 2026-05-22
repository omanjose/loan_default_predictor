import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/loan_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_utils.dart';
import 'loan_form_screen.dart';

class LoanDetailsScreen extends StatelessWidget {
  const LoanDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LoanController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loan Details'),
        actions: [
          Obx(() {
            final loan = controller.selectedLoan.value;
            if (loan == null) return const SizedBox();

            return PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  Get.to(() => LoanFormScreen(loan: loan));
                } else if (value == 'delete') {
                  _showDeleteDialog(context, controller, loan.id!);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 12),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: AppColors.error),
                      SizedBox(width: 12),
                      Text('Delete', style: TextStyle(color: AppColors.error)),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
      body: Obx(() {
        final loan = controller.selectedLoan.value;
        if (loan == null) {
          return const Center(child: Text('No loan selected'));
        }

        final borrower = controller.getBorrowerById(loan.borrowerId);

        Color statusColor;
        switch (loan.status.toLowerCase()) {
          case 'approved':
            statusColor = AppColors.success;
            break;
          case 'rejected':
            statusColor = AppColors.error;
            break;
          case 'pending':
            statusColor = AppColors.warning;
            break;
          default:
            statusColor = AppColors.textSecondary;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Loan Amount',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            loan.status.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppUtils.formatCurrency(loan.amount),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Loan #${loan.id}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Borrower Information'),
              _buildInfoCard([
                _buildInfoRow('Name', borrower?.fullName ?? 'Unknown'),
                _buildInfoRow('Phone', borrower?.phoneNumber ?? 'N/A'),
                _buildInfoRow('Monthly Income', borrower != null ? AppUtils.formatCurrency(borrower.monthlyIncome) : 'N/A'),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle('Loan Details'),
              _buildInfoCard([
                _buildInfoRow('Term', '${loan.term} months'),
                _buildInfoRow('Interest Rate', '${loan.interestRate}% per annum'),
                _buildInfoRow('Purpose', loan.purpose),
                _buildInfoRow('Disbursement Date', AppUtils.formatDate(loan.disbursementDate)),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle('Payment Information'),
              _buildInfoCard([
                _buildInfoRow('Monthly Payment', AppUtils.formatCurrency(loan.monthlyPayment)),
                _buildInfoRow('Total Repayment', AppUtils.formatCurrency(loan.totalRepayment)),
                _buildInfoRow('Total Interest', AppUtils.formatCurrency(loan.totalInterest)),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle('Loan History'),
              _buildInfoCard([
                _buildInfoRow('Previous Loans', loan.previousLoans?.toString() ?? '0'),
                _buildInfoRow('Previous Defaults', loan.previousDefaults?.toString() ?? '0'),
              ]),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, LoanController controller, int id) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Loan'),
        content: const Text('Are you sure you want to delete this loan? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.deleteLoan(id);
              Get.back();
              Get.back();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}