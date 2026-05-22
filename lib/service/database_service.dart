import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../utils/app_constants.dart';


class DatabaseService extends GetxService {
  static Database? _database;

  Future<DatabaseService> init() async {
    await _initDatabase();
    return this;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE ${AppConstants.usersTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        full_name TEXT NOT NULL,
        role TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Borrowers table
    await db.execute('''
      CREATE TABLE ${AppConstants.borrowersTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        age INTEGER NOT NULL,
        gender TEXT NOT NULL,
        marital_status TEXT NOT NULL,
        education_level TEXT NOT NULL,
        household_size INTEGER NOT NULL,
        dependents INTEGER NOT NULL,
        employment_type TEXT NOT NULL,
        monthly_income REAL NOT NULL,
        phone_number TEXT NOT NULL,
        address TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Loans table
    await db.execute('''
      CREATE TABLE ${AppConstants.loansTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        borrower_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        term INTEGER NOT NULL,
        interest_rate REAL NOT NULL,
        purpose TEXT NOT NULL,
        disbursement_date TEXT NOT NULL,
        status TEXT NOT NULL,
        previous_loans INTEGER,
        previous_defaults REAL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (borrower_id) REFERENCES ${AppConstants.borrowersTable}(id)
      )
    ''');

    // Predictions table
    await db.execute('''
      CREATE TABLE ${AppConstants.predictionsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        loan_id INTEGER NOT NULL,
        borrower_id INTEGER NOT NULL,
        default_probability REAL NOT NULL,
        risk_level TEXT NOT NULL,
        features TEXT NOT NULL,
        risk_factors TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (loan_id) REFERENCES ${AppConstants.loansTable}(id),
        FOREIGN KEY (borrower_id) REFERENCES ${AppConstants.borrowersTable}(id)
      )
    ''');

    // Insert demo admin user
    await db.insert(AppConstants.usersTable, {
      'email': 'admin@loandefault.com',
      'password': 'admin123', // In production, this should be hashed
      'full_name': 'Admin User',
      'role': 'admin',
      'created_at': DateTime.now().toIso8601String(),
    });

    // Insert demo loan officer
    await db.insert(AppConstants.usersTable, {
      'email': 'officer@loandefault.com',
      'password': 'officer123',
      'full_name': 'Loan Officer',
      'role': 'loan_officer',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades
    if (oldVersion < newVersion) {
      // Add upgrade logic here
    }
  }

  // Insert record
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }

  // Query records
  Future<List<Map<String, dynamic>>> query(
      String table, {
        String? where,
        List<dynamic>? whereArgs,
        String? orderBy,
        int? limit,
      }) async {
    final db = await database;
    return await db.query(
      table,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy,
      limit: limit,
    );
  }

  // Update record
  Future<int> update(
      String table,
      Map<String, dynamic> data, {
        required String where,
        required List<dynamic> whereArgs,
      }) async {
    final db = await database;
    return await db.update(
      table,
      data,
      where: where,
      whereArgs: whereArgs,
    );
  }

  // Delete record
  Future<int> delete(
      String table, {
        required String where,
        required List<dynamic> whereArgs,
      }) async {
    final db = await database;
    return await db.delete(
      table,
      where: where,
      whereArgs: whereArgs,
    );
  }

  // Raw query
  Future<List<Map<String, dynamic>>> rawQuery(String sql, [List<dynamic>? arguments]) async {
    final db = await database;
    return await db.rawQuery(sql, arguments);
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}