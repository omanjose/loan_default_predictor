import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/borrower_controller.dart';
import '../utils/app_colors.dart';
import '../utils/app_utils.dart';
import 'borrower_form_screen.dart';

class BorrowerDetailsScreen extends StatelessWidget {
  const BorrowerDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BorrowerController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrower Details'),
        actions: [
          Obx(() {
            final borrower = controller.selectedBorrower.value;
            if (borrower == null) return const SizedBox();

            return PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  Get.to(() => BorrowerFormScreen(borrower: borrower));
                } else if (value == 'delete') {
                  _showDeleteDialog(context, controller, borrower.id!);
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
        final borrower = controller.selectedBorrower.value;
        if (borrower == null) {
          return const Center(child: Text('No borrower selected'));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: Text(
                        borrower.fullName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 40,
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      borrower.fullName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      borrower.phoneNumber,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Personal Information'),
              _buildInfoCard([
                _buildInfoRow('Age', '${borrower.age} years'),
                _buildInfoRow('Gender', borrower.gender),
                _buildInfoRow('Marital Status', borrower.maritalStatus),
                _buildInfoRow('Education', borrower.educationLevel),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle('Household Information'),
              _buildInfoCard([
                _buildInfoRow('Household Size', '${borrower.householdSize} members'),
                _buildInfoRow('Dependents', '${borrower.dependents}'),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle('Employment & Income'),
              _buildInfoCard([
                _buildInfoRow('Employment Type', borrower.employmentType),
                _buildInfoRow('Monthly Income', AppUtils.formatCurrency(borrower.monthlyIncome)),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle('Contact Information'),
              _buildInfoCard([
                _buildInfoRow('Phone', borrower.phoneNumber),
                _buildInfoRow('Address', borrower.address),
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

  void _showDeleteDialog(BuildContext context, BorrowerController controller, int id) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Borrower'),
        content: const Text('Are you sure you want to delete this borrower? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.deleteBorrower(id);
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