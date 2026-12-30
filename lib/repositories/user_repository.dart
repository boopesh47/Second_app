import '../models/user_model.dart';
import '../services/firestore_service.dart';

/// Thin repository wrapper for user/department admin operations.
class UserRepository {
  final FirestoreService _service;
  UserRepository({FirestoreService? service}) : _service = service ?? FirestoreService();

  Stream<List<AppUser>> watchAllUsers() => _service.watchAllUsers();
}
