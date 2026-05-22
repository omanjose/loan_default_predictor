import 'package:get/get.dart';

import '../model/user_model.dart';
import '../service/database_service.dart';
import '../utils/app_constants.dart';

class UserRepository {
  final DatabaseService _db = Get.find<DatabaseService>();

  // Create user
  Future<int> createUser(User user) async {
    try {
      return await _db.insert(AppConstants.usersTable, user.toMap());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  // Get user by email
  Future<User?> getUserByEmail(String email) async {
    try {
      final results = await _db.query(
        AppConstants.usersTable,
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );

      if (results.isEmpty) return null;
      return User.fromMap(results.first);
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // Get user by ID
  Future<User?> getUserById(int id) async {
    try {
      final results = await _db.query(
        AppConstants.usersTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (results.isEmpty) return null;
      return User.fromMap(results.first);
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final results = await _db.query(
        AppConstants.usersTable,
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );
      return results.isNotEmpty;
    } catch (e) {
      throw Exception('Failed to check email: $e');
    }
  }

  // Validate login
  Future<User?> validateLogin(String email, String password) async {
    try {
      final results = await _db.query(
        AppConstants.usersTable,
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
        limit: 1,
      );

      if (results.isEmpty) return null;
      return User.fromMap(results.first);
    } catch (e) {
      throw Exception('Failed to validate login: $e');
    }
  }

  // Update user
  Future<int> updateUser(User user) async {
    try {
      return await _db.update(
        AppConstants.usersTable,
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  // Delete user
  Future<int> deleteUser(int id) async {
    try {
      return await _db.delete(
        AppConstants.usersTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  // Get all users
  Future<List<User>> getAllUsers() async {
    try {
      final results = await _db.query(
        AppConstants.usersTable,
        orderBy: 'created_at DESC',
      );
      return results.map((map) => User.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get users: $e');
    }
  }
}