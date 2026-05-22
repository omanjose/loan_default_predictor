import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loan_default_predictor/screens/home_screen.dart';

import '../controller/loan_controller.dart';
import '../model/loan_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../utils/app_utils.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custome_btn.dart';


class LoanFormScreen extends StatefulWidget {
  final Loan? loan;

  const LoanFormScreen({super.key, this.loan});

  @override
  State<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends State<LoanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<LoanController>();

  late final TextEditingController _amountController;
  late final TextEditingController _termController;
  late final TextEditingController _interestRateController;
  late final TextEditingController _previousLoansController;
  late final TextEditingController _previousDefaultsController;

  int? _selectedBorrowerId;
  String _selectedPurpose = AppConstants.loanPurposes[0];
  DateTime _disbursementDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.loan?.amount.toString() ?? '');
    _termController = TextEditingController(text: widget.loan?.term.toString() ?? '');
    _interestRateController = TextEditingController(text: widget.loan?.interestRate.toString() ?? '15');
    _previousLoansController = TextEditingController(text: widget.loan?.previousLoans?.toString() ?? '0');
    _previousDefaultsController = TextEditingController(text: widget.loan?.previousDefaults?.toString() ?? '0');

    if (widget.loan != null) {
      _selectedBorrowerId = widget.loan!.borrowerId;
      _selectedPurpose = widget.loan!.purpose;
      _disbursementDate = widget.loan!.disbursementDate;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _termController.dispose();
    _interestRateController.dispose();
    _previousLoansController.dispose();
    _previousDefaultsController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _disbursementDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _disbursementDate) {
      setState(() {
        _disbursementDate = picked;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedBorrowerId == null) {
        AppUtils.showError('Please select a borrower');
        return;
      }
        final loan = Loan(
          id: widget.loan?.id,
          borrowerId: _selectedBorrowerId!,
          amount: double.parse(_amountController.text),
          term: int.parse(_termController.text),
          interestRate: double.parse(_interestRateController.text),
          purpose: _selectedPurpose,
          disbursementDate: _disbursementDate,
          previousLoans: int.tryParse(_previousLoansController.text),
          previousDefaults: double.tryParse(_previousDefaultsController.text),
          status: widget.loan?.status ?? 'pending',
        );

        bool success;
        if (widget.loan == null) {
          success = await _controller.createLoan(loan);
          Get.offAll(HomeScreen());
        } else {
          success = await _controller.updateLoan(loan);
          Get.offAll(HomeScreen());
        }

        if (success) {
          Get.back();
        }
      }
    }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.loan == null ? 'Create Loan' : 'Edit Loan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(() {
                if (_controller.borrowers.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'No borrowers available. Please add a borrower first.',
                      style: TextStyle(color: AppColors.warning),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Select Borrower',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _selectedBorrowerId,
                      hint: const Text('Choose a borrower'),
                      items: _controller.borrowers.map((borrower) {
                        return DropdownMenuItem<int>(
                          value: borrower.id,
                          child: Text(borrower.fullName),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedBorrowerId = value),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) => value == null ? 'Please select a borrower' : null,
                    ),
                  ],
                );
              }),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _amountController,
                label: 'Loan Amount (₦)',
                hint: '0.00',
                keyboardType: TextInputType.number,
                // prefixIcon: Icons.attach_money,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))
                ],
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Required';
                  final amount = double.tryParse(value!);
                  if (amount == null || amount < AppConstants.minLoanAmount) {
                    return 'Minimum amount is ${AppUtils.formatCurrency(AppConstants.minLoanAmount.toDouble())}';
                  }
                  if (amount > AppConstants.maxLoanAmount) {
                    return 'Maximum amount is ${AppUtils.formatCurrency(AppConstants.maxLoanAmount.toDouble())}';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _termController,
                      label: 'Loan Term (months)',
                      hint: 'Months',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Required';
                        final term = int.tryParse(value!);
                        if (term == null || term < AppConstants.minLoanTerm || term > AppConstants.maxLoanTerm) {
                          return 'Between ${AppConstants.minLoanTerm}-${AppConstants.maxLoanTerm}';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _interestRateController,
                      label: 'Interest Rate (%)',
                      hint: '15.0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))
                      ],
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Loan Purpose',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedPurpose,
                    items: AppConstants.loanPurposes
                        .map((purpose) => DropdownMenuItem(
                      value: purpose,
                      child: Text(purpose),
                    ))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedPurpose = value!),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Disbursement Date',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: AppColors.textSecondary),
                          const SizedBox(width: 12),
                          Text(
                            AppUtils.formatDate(_disbursementDate),
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _previousLoansController,
                      label: 'Previous Loans',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _previousDefaultsController,
                      label: 'Previous Defaults',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Obx(() => CustomButton(
                text: widget.loan == null ? 'Create Loan' : 'Update Loan',
                onPressed: _handleSubmit,
                isLoading: _controller.isLoading.value,
              )),
            ],
          ),
        ),
      ),
    );
  }
}