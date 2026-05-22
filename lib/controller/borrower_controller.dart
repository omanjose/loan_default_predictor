import 'package:get/get.dart';

import '../model/borrower_model.dart';
import '../repository/borrower_repository.dart';
import '../utils/app_utils.dart';

class BorrowerController extends GetxController {
  final _borrowerRepo = BorrowerRepository();

  final RxBool isLoading = false.obs;
  final RxList<Borrower> borrowers = <Borrower>[].obs;
  final Rx<Borrower?> selectedBorrower = Rx<Borrower?>(null);

  @override
  void onInit() {
    super.onInit();
    loadBorrowers();
  }

  Future<void> loadBorrowers() async {
    try {
      isLoading.value = true;
      borrowers.value = await _borrowerRepo.getAllBorrowers();
    } catch (e) {
      AppUtils.showError('Failed to load borrowers: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchBorrowers(String query) async {
    try {
      isLoading.value = true;
      if (query.isEmpty) {
        await loadBorrowers();
      } else {
        borrowers.value = await _borrowerRepo.searchBorrowers(query);
      }
    } catch (e) {
      AppUtils.showError('Search failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createBorrower(Borrower borrower) async {
    try {
      isLoading.value = true;
      final id = await _borrowerRepo.createBorrower(borrower);

      if (id > 0) {
        await loadBorrowers();
        AppUtils.showSuccess('Borrower created successfully');
        return true;
      }
      return false;
    } catch (e) {
      AppUtils.showError('Failed to create borrower: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateBorrower(Borrower borrower) async {
    try {
      isLoading.value = true;
      final result = await _borrowerRepo.updateBorrower(borrower);

      if (result > 0) {
        await loadBorrowers();
        AppUtils.showSuccess('Borrower updated successfully');
        return true;
      }
      return false;
    } catch (e) {
      AppUtils.showError('Failed to update borrower: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteBorrower(int id) async {
    try {
      isLoading.value = true;
      await _borrowerRepo.deleteBorrower(id);
      await loadBorrowers();
      AppUtils.showSuccess('Borrower deleted successfully');
    } catch (e) {
      AppUtils.showError('Failed to delete borrower: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void selectBorrower(Borrower borrower) {
    selectedBorrower.value = borrower;
  }
}