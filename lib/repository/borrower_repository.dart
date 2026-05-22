import 'package:get/get.dart';

import '../model/borrower_model.dart';
import '../service/database_service.dart';
import '../utils/app_constants.dart';


class BorrowerRepository {
  final DatabaseService _db = Get.find<DatabaseService>();

  // Create borrower
  Future<int> createBorrower(Borrower borrower) async {
    try {
      return await _db.insert(AppConstants.borrowersTable, borrower.toMap());
    } catch (e) {
      throw Exception('Failed to create borrower: $e');
    }
  }

  // Get borrower by ID
  Future<Borrower?> getBorrowerById(int id) async {
    try {
      final results = await _db.query(
        AppConstants.borrowersTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (results.isEmpty) return null;
      return Borrower.fromMap(results.first);
    } catch (e) {
      throw Exception('Failed to get borrower: $e');
    }
  }

  // Get all borrowers
  Future<List<Borrower>> getAllBorrowers() async {
    try {
      final results = await _db.query(
        AppConstants.borrowersTable,
        orderBy: 'created_at DESC',
      );
      return results.map((map) => Borrower.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get borrowers: $e');
    }
  }

  // Search borrowers
  Future<List<Borrower>> searchBorrowers(String query) async {
    try {
      final results = await _db.query(
        AppConstants.borrowersTable,
        where: 'full_name LIKE ? OR phone_number LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
        orderBy: 'created_at DESC',
      );
      return results.map((map) => Borrower.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to search borrowers: $e');
    }
  }

  // Update borrower
  Future<int> updateBorrower(Borrower borrower) async {
    try {
      return await _db.update(
        AppConstants.borrowersTable,
        borrower.toMap(),
        where: 'id = ?',
        whereArgs: [borrower.id],
      );
    } catch (e) {
      throw Exception('Failed to update borrower: $e');
    }
  }

  // Delete borrower
  Future<int> deleteBorrower(int id) async {
    try {
      return await _db.delete(
        AppConstants.borrowersTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete borrower: $e');
    }
  }

  // Get borrowers count
  Future<int> getBorrowersCount() async {
    try {
      final results = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.borrowersTable}',
      );
      return results.first['count'] as int;
    } catch (e) {
      throw Exception('Failed to get count: $e');
    }
  }

  // Check if phone number exists
  Future<bool> phoneNumberExists(String phoneNumber, {int? excludeId}) async {
    try {
      String where = 'phone_number = ?';
      List<dynamic> whereArgs = [phoneNumber];

      if (excludeId != null) {
        where += ' AND id != ?';
        whereArgs.add(excludeId);
      }

      final results = await _db.query(
        AppConstants.borrowersTable,
        where: where,
        whereArgs: whereArgs,
        limit: 1,
      );
      return results.isNotEmpty;
    } catch (e) {
      throw Exception('Failed to check phone number: $e');
    }
  }
}