import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/department_model.dart';
import '../models/notification_model.dart';
import '../models/report_model.dart';
import '../models/user_model.dart';
import '../utilities/app_mode.dart';
import '../utilities/constants.dart';
import '../utilities/demo_data.dart';

class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection(AppConstants.reportsCollection);
  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(AppConstants.usersCollection);
  CollectionReference<Map<String, dynamic>> get _departments =>
      _db.collection(AppConstants.departmentsCollection);
  CollectionReference<Map<String, dynamic>> get _notifications =>
      _db.collection(AppConstants.notificationsCollection);

  // ---------------- Reports ----------------
  Future<String> createReport(ReportModel report) async {
    if (AppMode.isDemo) {
      DemoData.reports.insert(0, report);
      return report.id;
    }
    final doc = await _reports.add({
      'citizenId': report.citizenId,
      'citizenName': report.citizenName,
      'title': report.title,
      'description': report.description,
      'category': report.category,
      'imageUrl': report.imageUrl,
      'latitude': report.latitude,
      'longitude': report.longitude,
      'addressNote': report.addressNote,
      'createdAt': FieldValue.serverTimestamp(),
      'status': AppConstants.statusPending,
      'assignedDepartmentId': null,
      'assignedDepartmentName': null,
      'assignedAuthorityId': null,
      'assignedAuthorityName': null,
      'resolutionComments': null,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': report.citizenId,
    });
    await _addStatusHistory(doc.id, AppConstants.statusPending, report.citizenId, 'Report submitted.');
    return doc.id;
  }

  Stream<List<ReportModel>> watchAllReports() {
    if (AppMode.isDemo) return Stream.periodic(const Duration(milliseconds: 800), (_) => List<ReportModel>.from(DemoData.reports));
    return _reports.orderBy('createdAt', descending: true).snapshots().map(
          (s) => s.docs.map((d) => ReportModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  Stream<List<ReportModel>> watchReportsByCitizen(String citizenId) {
    if (AppMode.isDemo) {
      return Stream.periodic(const Duration(milliseconds: 800), (_) => DemoData.reports.where((r) => r.citizenId == citizenId).toList());
    }
    return _reports
        .where('citizenId', isEqualTo: citizenId)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => ReportModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  Stream<List<ReportModel>> watchReportsForAuthority({
    required String authorityId,
    String? departmentId,
  }) {
    if (AppMode.isDemo) {
      return Stream.periodic(const Duration(milliseconds: 800), (_) => DemoData.reports.where((r) {
        if (departmentId != null && departmentId.isNotEmpty) return r.assignedDepartmentId == departmentId;
        return r.assignedAuthorityId == authorityId;
      }).toList());
    }
    Query<Map<String, dynamic>> q = _reports;
    if (departmentId != null && departmentId.isNotEmpty) {
      q = q.where('assignedDepartmentId', isEqualTo: departmentId);
    } else {
      q = q.where('assignedAuthorityId', isEqualTo: authorityId);
    }
    return q.snapshots().map((s) {
      final list = s.docs.map((d) => ReportModel.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  Future<ReportModel?> getReportById(String id) async {
    if (AppMode.isDemo) {
      try { return DemoData.reports.firstWhere((r) => r.id == id); } catch (_) { return null; }
    }
    final doc = await _reports.doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return ReportModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> updateReportStatus({
    required String reportId,
    required String newStatus,
    required String actorId,
    String? resolutionComments,
  }) async {
    if (AppMode.isDemo) {
      final i = DemoData.reports.indexWhere((r) => r.id == reportId);
      if (i != -1) {
        final r = DemoData.reports[i];
        DemoData.reports[i] = ReportModel(
          id: r.id, citizenId: r.citizenId, citizenName: r.citizenName, title: r.title,
          description: r.description, category: r.category, imageUrl: r.imageUrl,
          latitude: r.latitude, longitude: r.longitude, addressNote: r.addressNote,
          createdAt: r.createdAt, status: newStatus, assignedDepartmentId: r.assignedDepartmentId,
          assignedDepartmentName: r.assignedDepartmentName, assignedAuthorityId: r.assignedAuthorityId,
          assignedAuthorityName: r.assignedAuthorityName, resolutionComments: resolutionComments ?? r.resolutionComments,
          updatedAt: DateTime.now(), lastUpdatedBy: actorId,
        );
      }
      return;
    }
    final updates = <String, dynamic>{
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': actorId,
    };
    if (resolutionComments != null) {
      updates['resolutionComments'] = resolutionComments;
    }
    await _reports.doc(reportId).update(updates);
    await _addStatusHistory(reportId, newStatus, actorId, resolutionComments ?? '');
  }

  Future<void> assignReport({
    required String reportId,
    required String departmentId,
    required String departmentName,
    String? authorityId,
    String? authorityName,
    required String actorId,
  }) async {
    if (AppMode.isDemo) return;
    await _reports.doc(reportId).update({
      'assignedDepartmentId': departmentId,
      'assignedDepartmentName': departmentName,
      'assignedAuthorityId': authorityId,
      'assignedAuthorityName': authorityName,
      'updatedAt': FieldValue.serverTimestamp(),
      'lastUpdatedBy': actorId,
    });
    await _reports.doc(reportId).collection('assignmentHistory').add({
      'departmentId': departmentId,
      'departmentName': departmentName,
      'authorityId': authorityId,
      'authorityName': authorityName,
      'assignedBy': actorId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _addStatusHistory(String reportId, String status, String actorId, String note) async {
    if (AppMode.isDemo) return;
    await _reports.doc(reportId).collection('statusHistory').add({
      'status': status,
      'actorId': actorId,
      'note': note,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> watchStatusHistory(String reportId) {
    if (AppMode.isDemo) {
      return Stream.value([
        {'status': 'PENDING', 'note': 'Report submitted (demo).', 'createdAt': Timestamp.now()},
      ]);
    }
    return _reports
        .doc(reportId)
        .collection('statusHistory')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  // ---------------- Users ----------------
  Stream<List<AppUser>> watchAllUsers() {
    if (AppMode.isDemo) return Stream.periodic(const Duration(milliseconds: 800), (_) => List<AppUser>.from(DemoData.users));
    return _users.orderBy('createdAt', descending: true).snapshots().map(
          (s) => s.docs.map((d) => AppUser.fromMap(d.data(), d.id)).toList(),
        );
  }

  Future<void> updateUserProfile(String uid, {String? name, String? phone}) async {
    if (AppMode.isDemo) return;
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name.trim();
    if (phone != null) updates['phone'] = phone.trim().isEmpty ? null : phone.trim();
    if (updates.isEmpty) return;
    await _users.doc(uid).update(updates);
  }

  Future<void> setUserActive(String uid, bool isActive) async { if (AppMode.isDemo) return; await _users.doc(uid).update({'isActive': isActive}); }
  Future<void> updateUserRole({required String uid, required String role, String? departmentId, String? departmentName}) async {
    if (AppMode.isDemo) return;
    await _users.doc(uid).update({'role': role, 'departmentId': departmentId, 'departmentName': departmentName});
  }

  // ---------------- Departments ----------------
  Stream<List<DepartmentModel>> watchDepartments() {
    if (AppMode.isDemo) return Stream.periodic(const Duration(milliseconds: 800), (_) => List<DepartmentModel>.from(DemoData.departments));
    return _departments.orderBy('name').snapshots().map(
          (s) => s.docs.map((d) => DepartmentModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  Future<void> addDepartment({required String name, required String description}) async {
    if (AppMode.isDemo) return;
    await _departments.add({'name': name.trim(), 'description': description.trim(), 'isActive': true});
  }

  Future<void> updateDepartment(String id, {required String name, required String description, required bool isActive}) async {
    if (AppMode.isDemo) return;
    await _departments.doc(id).update({'name': name.trim(), 'description': description.trim(), 'isActive': isActive});
  }

  Future<void> seedDefaultDepartments() async {
    if (AppMode.isDemo) return;
    final existing = await _departments.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    for (final name in AppConstants.defaultDepartments) {
      await _departments.add({'name': name, 'description': ' department responsible for accessibility-related issues.', 'isActive': true});
    }
  }

  // ---------------- Notifications ----------------
  Future<void> createNotification({required String userId, required String title, required String message, required String type, String? reportId}) async {
    if (AppMode.isDemo) return;
    await _notifications.add({'userId': userId, 'title': title, 'message': message, 'type': type, 'reportId': reportId, 'isRead': false, 'createdAt': FieldValue.serverTimestamp()});
  }

  Stream<List<AppNotification>> watchNotifications(String userId) {
    if (AppMode.isDemo) return Stream.periodic(const Duration(milliseconds: 800), (_) => DemoData.notifications.where((n) => n.userId == userId).toList());
    return _notifications.where('userId', isEqualTo: userId).snapshots().map((s) {
      final list = s.docs.map((d) => AppNotification.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
      return list;
    });
  }

  Future<void> markNotificationRead(String id) async { if (AppMode.isDemo) return; await _notifications.doc(id).update({'isRead': true}); }
  Future<void> markAllNotificationsRead(String userId) async {
    if (AppMode.isDemo) return;
    final batch = _db.batch();
    final unread = await _notifications.where('userId', isEqualTo: userId).where('isRead', isEqualTo: false).get();
    for (final doc in unread.docs) { batch.update(doc.reference, {'isRead': true}); }
    await batch.commit();
  }
}



