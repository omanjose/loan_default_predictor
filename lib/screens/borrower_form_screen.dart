import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:loan_default_predictor/controller/home_controller.dart';
import 'package:loan_default_predictor/screens/home_screen.dart';

import '../controller/borrower_controller.dart';
import '../model/borrower_model.dart';
import '../utils/app_constants.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custome_btn.dart';


class BorrowerFormScreen extends StatefulWidget {
  final Borrower? borrower;

  const BorrowerFormScreen({super.key, this.borrower});

  @override
  State<BorrowerFormScreen> createState() => _BorrowerFormScreenState();
}

class _BorrowerFormScreenState extends State<BorrowerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _controller = Get.find<BorrowerController>();
  final _homeController = Get.put(HomeController());

  late final TextEditingController _fullNameController;
  late final TextEditingController _ageController;
  late final TextEditingController _householdSizeController;
  late final TextEditingController _dependentsController;
  late final TextEditingController _monthlyIncomeController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;

  String _selectedGender = AppConstants.genders[0];
  String _selectedMaritalStatus = AppConstants.maritalStatuses[0];
  String _selectedEducation = AppConstants.educationLevels[0];
  String _selectedEmployment = AppConstants.employmentTypes[0];

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(text: widget.borrower?.fullName);
    _ageController = TextEditingController(text: widget.borrower?.age.toString() ?? '');
    _householdSizeController = TextEditingController(text: widget.borrower?.householdSize.toString() ?? '');
    _dependentsController = TextEditingController(text: widget.borrower?.dependents.toString() ?? '');
    _monthlyIncomeController = TextEditingController(text: widget.borrower?.monthlyIncome.toString() ?? '');
    _phoneController = TextEditingController(text: widget.borrower?.phoneNumber);
    _addressController = TextEditingController(text: widget.borrower?.address);

    if (widget.borrower != null) {
      _selectedGender = widget.borrower!.gender;
      _selectedMaritalStatus = widget.borrower!.maritalStatus;
      _selectedEducation = widget.borrower!.educationLevel;
      _selectedEmployment = widget.borrower!.employmentType;
    }
  }

  void clearFields(){
    _fullNameController.clear();
    _ageController.clear();
    _householdSizeController.clear();
    _dependentsController.clear();
    _monthlyIncomeController.clear();
    _phoneController.clear();
    _addressController.clear();

  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _ageController.dispose();
    _householdSizeController.dispose();
    _dependentsController.dispose();
    _monthlyIncomeController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      final borrower = Borrower(
        id: widget.borrower?.id,
        fullName: _fullNameController.text.trim(),
        age: int.parse(_ageController.text),
        gender: _selectedGender,
        maritalStatus: _selectedMaritalStatus,
        educationLevel: _selectedEducation,
        householdSize: int.parse(_householdSizeController.text),
        dependents: int.parse(_dependentsController.text),
        employmentType: _selectedEmployment,
        monthlyIncome: double.parse(_monthlyIncomeController.text),
        phoneNumber: _phoneController.text.trim(),
        address: _addressController.text.trim(),
      );

      bool success;
      if (widget.borrower == null) {
        success = await _controller.createBorrower(borrower);
        _homeController.loadDashboardData();
        Get.offAll(HomeScreen());
      } else {
        success = await _controller.updateBorrower(borrower);
        _homeController.loadDashboardData();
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
        title: Text(widget.borrower == null ? 'Add Borrower' : 'Edit Borrower'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _fullNameController,
                label: 'Full Name',
                hint: 'Enter full name',
                prefixIcon: Icons.person,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _ageController,
                      label: 'Age',
                      hint: 'Age',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value?.isEmpty ?? true) return 'Required';
                        final age = int.tryParse(value!);
                        if (age == null || age < 18 || age > 100) {
                          return 'Invalid age';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Gender',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedGender,
                          items: AppConstants.genders
                              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                              .toList(),
                          onChanged: (value) => setState(() => _selectedGender = value!),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Marital Status',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedMaritalStatus,
                    items: AppConstants.maritalStatuses
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedMaritalStatus = value!),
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
                    'Education Level',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedEducation,
                    items: AppConstants.educationLevels
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedEducation = value!),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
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
                      controller: _householdSizeController,
                      label: 'Household Size',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _dependentsController,
                      label: 'Dependents',
                      hint: '0',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                    'Employment Type',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedEmployment,
                    items: AppConstants.employmentTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedEmployment = value!),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _monthlyIncomeController,
                label: 'Monthly Income (₦)',
                hint: '0.00',
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))
                ],
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                label: 'Phone Number',
                hint: '08012345678',
                keyboardType: TextInputType.phone,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                label: 'Address',
                hint: 'Enter address',
                maxLines: 3,
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 24),
              Obx(() => CustomButton(
                text: widget.borrower == null ? 'Add Borrower' : 'Update Borrower',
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