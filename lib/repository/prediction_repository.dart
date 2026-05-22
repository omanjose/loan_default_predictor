import 'package:get/get.dart';

import '../model/prediction_model.dart';
import '../service/database_service.dart';
import '../utils/app_constants.dart';

class PredictionRepository {
  final DatabaseService _db = Get.find<DatabaseService>();

  // Create prediction
  Future<int> createPrediction(Prediction prediction) async {
    try {
      return await _db.insert(AppConstants.predictionsTable, prediction.toMap());
    } catch (e) {
      throw Exception('Failed to create prediction: $e');
    }
  }

  // Get prediction by ID
  Future<Prediction?> getPredictionById(int id) async {
    try {
      final results = await _db.query(
        AppConstants.predictionsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (results.isEmpty) return null;
      return Prediction.fromMap(results.first);
    } catch (e) {
      throw Exception('Failed to get prediction: $e');
    }
  }

  // Get prediction by loan ID
  Future<Prediction?> getPredictionByLoanId(int loanId) async {
    try {
      final results = await _db.query(
        AppConstants.predictionsTable,
        where: 'loan_id = ?',
        whereArgs: [loanId],
        orderBy: 'created_at DESC',
        limit: 1,
      );

      if (results.isEmpty) return null;
      return Prediction.fromMap(results.first);
    } catch (e) {
      throw Exception('Failed to get prediction: $e');
    }
  }

  // Get all predictions
  Future<List<Prediction>> getAllPredictions() async {
    try {
      final results = await _db.query(
        AppConstants.predictionsTable,
        orderBy: 'created_at DESC',
      );
      return results.map((map) => Prediction.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get predictions: $e');
    }
  }

  // Get predictions by borrower ID
  Future<List<Prediction>> getPredictionsByBorrowerId(int borrowerId) async {
    try {
      final results = await _db.query(
        AppConstants.predictionsTable,
        where: 'borrower_id = ?',
        whereArgs: [borrowerId],
        orderBy: 'created_at DESC',
      );
      return results.map((map) => Prediction.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get predictions: $e');
    }
  }

  // Get predictions by risk level
  Future<List<Prediction>> getPredictionsByRiskLevel(String riskLevel) async {
    try {
      final results = await _db.query(
        AppConstants.predictionsTable,
        where: 'risk_level = ?',
        whereArgs: [riskLevel],
        orderBy: 'created_at DESC',
      );
      return results.map((map) => Prediction.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get predictions: $e');
    }
  }

  // Update prediction
  Future<int> updatePrediction(Prediction prediction) async {
    try {
      return await _db.update(
        AppConstants.predictionsTable,
        prediction.toMap(),
        where: 'id = ?',
        whereArgs: [prediction.id],
      );
    } catch (e) {
      throw Exception('Failed to update prediction: $e');
    }
  }

  // Delete prediction
  Future<int> deletePrediction(int id) async {
    try {
      return await _db.delete(
        AppConstants.predictionsTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete prediction: $e');
    }
  }

  // Get predictions count
  Future<int> getPredictionsCount() async {
    try {
      final results = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.predictionsTable}',
      );
      return results.first['count'] as int;
    } catch (e) {
      throw Exception('Failed to get count: $e');
    }
  }

  // Get predictions statistics
  Future<Map<String, dynamic>> getPredictionsStatistics() async {
    try {
      final totalPredictions = await getPredictionsCount();

      final lowRiskResults = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.predictionsTable} WHERE risk_level = ?',
        [AppConstants.lowRisk],
      );
      final lowRiskCount = lowRiskResults.first['count'] as int;

      final mediumRiskResults = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.predictionsTable} WHERE risk_level = ?',
        [AppConstants.mediumRisk],
      );
      final mediumRiskCount = mediumRiskResults.first['count'] as int;

      final highRiskResults = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.predictionsTable} WHERE risk_level = ?',
        [AppConstants.highRisk],
      );
      final highRiskCount = highRiskResults.first['count'] as int;

      final veryHighRiskResults = await _db.rawQuery(
        'SELECT COUNT(*) as count FROM ${AppConstants.predictionsTable} WHERE risk_level = ?',
        [AppConstants.veryHighRisk],
      );
      final veryHighRiskCount = veryHighRiskResults.first['count'] as int;

      final avgProbabilityResults = await _db.rawQuery(
        'SELECT AVG(default_probability) as avg FROM ${AppConstants.predictionsTable}',
      );
      final avgProbability = (avgProbabilityResults.first['avg'] as num?)?.toDouble() ?? 0.0;

      return {
        'totalPredictions': totalPredictions,
        'lowRiskCount': lowRiskCount,
        'mediumRiskCount': mediumRiskCount,
        'highRiskCount': highRiskCount,
        'veryHighRiskCount': veryHighRiskCount,
        'avgProbability': avgProbability,
      };
    } catch (e) {
      throw Exception('Failed to get statistics: $e');
    }
  }

  // Get recent predictions
  Future<List<Prediction>> getRecentPredictions({int limit = 10}) async {
    try {
      final results = await _db.query(
        AppConstants.predictionsTable,
        orderBy: 'created_at DESC',
        limit: limit,
      );
      return results.map((map) => Prediction.fromMap(map)).toList();
    } catch (e) {
      throw Exception('Failed to get predictions: $e');
    }
  }
}