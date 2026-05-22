import 'package:get/get.dart';

import '../model/loan_model.dart';
import '../service/database_service.dart';
import '../utils/app_constants.dart';

class LoanRepository {
  final DatabaseService _db = Get.find<DatabaseService>();

  // Create loan
  Future<int> createLoan(Loan loan) async {
    try {
      return await _db.insert(AppConstants.loansTable, loan.toMap());
    } catch (e) {
      throw Exception('Failed to create loan: $e');
    }
  }

  // Get loan by ID
  Future<Loan?> getLoanById(int id) async {
    try {
      final results = await _db.query(
        AppConstants.loansTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (results.isEmpty) return null;
      return Loan.fromMap(results.first);
    } catch (e) {
      throw Exception('Failed to get loan: $e');
    }
  }

  // Get all loans
  Future<List<Loan>> getAllLoans() async {
    try {
      final results = await _db.query(
        AppConstants.loansTable,
        orderBy: 'created_at DESC',
      );
      return results.map((map) => Loan.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get loans: $e');
    }
  }

  // Get loans by borrower ID
  Future<List<Loan>> getLoansByBorrowerId(int borrowerId) async {
    try {
      final results = await _db.query(
        AppConstants.loansTable,
        where: 'borrower_id = ?',
        whereArgs: [borrowerId],
        orderBy: 'created_at DESC',
      );
      return results.map((map) => Loan.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get loans: $e');
    }
  }

  // Get loans by status
  Future<List<Loan>> getLoansByStatus(String status) async {
    try {
      final results = await _db.query(
        AppConstants.loansTable,
        where: 'status = ?',
        whereArgs: [status],
        orderBy: 'created_at DESC',
      );
      return results.map((map) => Loan.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get loans: $e');
    }
  }

  // Update loan
  Future<int> updateLoan(Loan loan) async {
    try {
      return await _db.update(
        AppConstants.loansTable,
        loan.toMap(),
        where: 'id = ?',
        whereArgs: [loan.id],
      );
    } catch (e) {
      throw Exception('Failed to update loan: $e');
    }
  }

  // Delete loan
  Future<int> deleteLoan(int id) async {
    try {
      return await _db.delete(
        AppConstants.loansTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete loan: $e');
    }
  }

  // Get loans count
  Future<int> getLoansCount() async {
    try {
      final results = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.loansTable}',
      );
      return results.first['count'] as int;
    } catch (e) {
      throw Exception('Failed to get count: $e');
    }
  }

  // Get total loan amount
  Future<double> getTotalLoanAmount() async {
    try {
      final results = await _db.rawQuery(
        'SELECT SUM(amount) as total FROM ${AppConstants.loansTable}',
      );
      return (results.first['total'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      throw Exception('Failed to get total: $e');
    }
  }

  // Get loans statistics
  Future<Map<String, dynamic>> getLoansStatistics() async {
    try {
      final totalLoans = await getLoansCount();
      final totalAmount = await getTotalLoanAmount();

      final pendingResults = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.loansTable} WHERE status = ?',
        ['pending'],
      );
      final pendingCount = pendingResults.first['count'] as int;

      final approvedResults = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.loansTable} WHERE status = ?',
        ['approved'],
      );
      final approvedCount = approvedResults.first['count'] as int;

      final rejectedResults = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.loansTable} WHERE status = ?',
        ['rejected'],
      );
      final rejectedCount = rejectedResults.first['count'] as int;

      return {
        'totalLoans': totalLoans,
        'totalAmount': totalAmount,
        'pendingCount': pendingCount,
        'approvedCount': approvedCount,
        'rejectedCount': rejectedCount,
      };
    } catch (e) {
      throw Exception('Failed to get statistics: $e');
    }
  }
}