import 'package:get/get.dart';

import '../model/borrower_model.dart';
import '../model/loan_model.dart';
import '../repository/borrower_repository.dart';
import '../repository/loan_repository.dart';
import '../utils/app_utils.dart';


class LoanController extends GetxController {
  final _loanRepo = LoanRepository();
  final _borrowerRepo = BorrowerRepository();

  final RxBool isLoading = false.obs;
  final RxList<Loan> loans = <Loan>[].obs;
  final RxList<Borrower> borrowers = <Borrower>[].obs;
  final Rx<Loan?> selectedLoan = Rx<Loan?>(null);

  @override
  void onInit() {
    super.onInit();
    loadLoans();
    loadBorrowers();
  }

  Future<void> loadLoans() async {
    try {
      isLoading.value = true;
      loans.value = await _loanRepo.getAllLoans();
    } catch (e) {
      AppUtils.showError('Failed to load loans: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadBorrowers() async {
    try {
      borrowers.value = await _borrowerRepo.getAllBorrowers();
    } catch (e) {
      print('Error loading borrowers: $e');
    }
  }

  Future<bool> createLoan(Loan loan) async {
    try {
      isLoading.value = true;
      final id = await _loanRepo.createLoan(loan);

      if (id > 0) {
        await loadLoans();
        AppUtils.showSuccess('Loan created successfully');
        return true;
      }
      return false;
    } catch (e) {
      AppUtils.showError('Failed to create loan: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateLoan(Loan loan) async {
    try {
      isLoading.value = true;
      final result = await _loanRepo.updateLoan(loan);

      if (result > 0) {
        await loadLoans();
        AppUtils.showSuccess('Loan updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      AppUtils.showError('Failed to update loan: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteLoan(int id) async {
    try {
      isLoading.value = true;
      await _loanRepo.deleteLoan(id);
      await loadLoans();
      AppUtils.showSuccess('Loan deleted successfully');
    } catch (e) {
      AppUtils.showError('Failed to delete loan: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void selectLoan(Loan loan) {
    selectedLoan.value = loan;
  }

  Borrower? getBorrowerById(int id) {
    return borrowers.firstWhereOrNull((b) => b.id == id);
  }
}
