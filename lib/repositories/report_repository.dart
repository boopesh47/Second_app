import '../models/report_model.dart';
import '../services/firestore_service.dart';

/// Thin repository wrapper around [FirestoreService] for report operations.
/// Keeps screen code simple and makes future data-source changes easier.
class ReportRepository {
  final FirestoreService _service;
  ReportRepository({FirestoreService? service}) : _service = service ?? FirestoreService();

  Stream<List<ReportModel>> watchAll() => _service.watchAllReports();
  Stream<List<ReportModel>> watchByCitizen(String citizenId) => _service.watchReportsByCitizen(citizenId);
  Stream<List<ReportModel>> watchForAuthority({required String authorityId, String? departmentId}) =>
      _service.watchReportsForAuthority(authorityId: authorityId, departmentId: departmentId);
}
